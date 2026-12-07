/*
 * Samsung Galaxy S23 Ultra (SM8550-AC / Adreno 740) Native Optimizer v2
 * + Vulkan AMD FidelityFX Super Resolution 1.0 (EASU + RCAS)
 * + Vulkan Motion-Compensated Frame Generation (2x Smooth FPS)
 *
 * Target APK: com.thegwchr.fuzzy v1.61.1 (arm64-v8a, 16KB ELF page-aligned)
 */

#include "bionic_arm64.h"
#include <jni.h>
#include "vulkan_cdef.h"
#include "fsr_fg_shaders.h"

#ifndef VK_TRUE
#define VK_TRUE 1U
#endif
#ifndef VK_FALSE
#define VK_FALSE 0U
#endif
#ifndef VK_SUBPASS_EXTERNAL
#define VK_SUBPASS_EXTERNAL (~0U)
#endif
#ifndef VK_QUEUE_FAMILY_IGNORED
#define VK_QUEUE_FAMILY_IGNORED (~0U)
#endif

#define LOG_TAG "S23UltraOpt"
#define ANDROID_LOG_INFO 4
#define ANDROID_LOG_WARN 5
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGW(...) __android_log_print(ANDROID_LOG_WARN, LOG_TAG, __VA_ARGS__)

/* Qualcomm KGSL ioctl for Adreno GPU power control (note: 0 = turbo/no-slumber, 1 = default) */
#define KGSL_IOC_TYPE 0x09
#define KGSL_PROP_PWRCTRL 0x0000000EUL

struct kgsl_device_getproperty {
    unsigned int type;
    void *value;
    size_t sizebytes;
};

#define _IOW_KGSL(type, nr, sz) \
    ((unsigned int)((1U << 30) | (((sz) & 0x3FFFU) << 16) | (((type) & 0xFFU) << 8) | ((nr) & 0xFFU)))
#define IOCTL_KGSL_DEVICE_SETPROPERTY \
    _IOW_KGSL(KGSL_IOC_TYPE, 0x32, sizeof(struct kgsl_device_getproperty))

typedef void (*pfn_adrenotools_set_turbo)(bool turbo);

/* Configuration state */
static pthread_mutex_t g_lock = PTHREAD_MUTEX_INITIALIZER;
static int g_is_s23_ultra_soc = 0;
static int g_fsr_mode = 0;          /* 0=Off, 1=UltraQ(1.3x), 2=Quality(1.5x), 3=Balanced(1.7x), 4=Perf(2.0x) */
static float g_rcas_sharpness = 0.55f;
static int g_fg_mode = 0;           /* 0=Off, 1=2x Motion-Compensated Frame Gen */
static uint32_t g_target_out_w = 0;
static uint32_t g_target_out_h = 0;
static int g_hooks_installed = 0;

/* Push constants matching fsr1_easu_rcas.frag & fg_motion_fsr.frag (48 bytes) */
typedef struct {
    float inSize[2];
    float invInSize[2];
    float outSize[2];
    float invOutSize[2];
    float rcasStrength;
    float easuEnabled;
    float motionScale;
    float pad0;
} FsrFgPushConsts;

_Static_assert(sizeof(FsrFgPushConsts) == 48, "FsrFgPushConsts must be 48 bytes");
_Static_assert(sizeof(VkSwapchainCreateInfoKHR) == 104, "VkSwapchainCreateInfoKHR LP64 size");
_Static_assert(sizeof(VkSurfaceCapabilitiesKHR) == 52, "VkSurfaceCapabilitiesKHR LP64 size");

/* Real driver Vulkan function pointers */
static PFN_vkGetInstanceProcAddr real_vkGetInstanceProcAddr = NULL;
static PFN_vkCreateInstance real_vkCreateInstance = NULL;
static PFN_vkCreateDevice real_vkCreateDevice = NULL;
static PFN_vkDestroyDevice real_vkDestroyDevice = NULL;
static PFN_vkGetDeviceProcAddr real_vkGetDeviceProcAddr = NULL;
static PFN_vkGetDeviceQueue real_vkGetDeviceQueue = NULL;

static PFN_vkGetPhysicalDeviceSurfaceCapabilitiesKHR real_vkGetPhysicalDeviceSurfaceCapabilitiesKHR = NULL;
static PFN_vkGetPhysicalDeviceMemoryProperties real_vkGetPhysicalDeviceMemoryProperties = NULL;
static PFN_vkGetPhysicalDeviceQueueFamilyProperties real_vkGetPhysicalDeviceQueueFamilyProperties = NULL;

static PFN_vkCreateSwapchainKHR real_vkCreateSwapchainKHR = NULL;
static PFN_vkDestroySwapchainKHR real_vkDestroySwapchainKHR = NULL;
static PFN_vkGetSwapchainImagesKHR real_vkGetSwapchainImagesKHR = NULL;
static PFN_vkAcquireNextImageKHR real_vkAcquireNextImageKHR = NULL;
static PFN_vkQueueSubmit real_vkQueueSubmit = NULL;
static PFN_vkQueuePresentKHR real_vkQueuePresentKHR = NULL;
static PFN_vkDeviceWaitIdle real_vkDeviceWaitIdle = NULL;

static PFN_vkCreateImage real_vkCreateImage = NULL;
static PFN_vkDestroyImage real_vkDestroyImage = NULL;
static PFN_vkGetImageMemoryRequirements real_vkGetImageMemoryRequirements = NULL;
static PFN_vkAllocateMemory real_vkAllocateMemory = NULL;
static PFN_vkFreeMemory real_vkFreeMemory = NULL;
static PFN_vkBindImageMemory real_vkBindImageMemory = NULL;
static PFN_vkCreateImageView real_vkCreateImageView = NULL;
static PFN_vkDestroyImageView real_vkDestroyImageView = NULL;
static PFN_vkCreateSampler real_vkCreateSampler = NULL;
static PFN_vkDestroySampler real_vkDestroySampler = NULL;
static PFN_vkCreateShaderModule real_vkCreateShaderModule = NULL;
static PFN_vkDestroyShaderModule real_vkDestroyShaderModule = NULL;
static PFN_vkCreateDescriptorSetLayout real_vkCreateDescriptorSetLayout = NULL;
static PFN_vkDestroyDescriptorSetLayout real_vkDestroyDescriptorSetLayout = NULL;
static PFN_vkCreateDescriptorPool real_vkCreateDescriptorPool = NULL;
static PFN_vkDestroyDescriptorPool real_vkDestroyDescriptorPool = NULL;
static PFN_vkAllocateDescriptorSets real_vkAllocateDescriptorSets = NULL;
static PFN_vkUpdateDescriptorSets real_vkUpdateDescriptorSets = NULL;
static PFN_vkCreatePipelineLayout real_vkCreatePipelineLayout = NULL;
static PFN_vkDestroyPipelineLayout real_vkDestroyPipelineLayout = NULL;
static PFN_vkCreateRenderPass real_vkCreateRenderPass = NULL;
static PFN_vkDestroyRenderPass real_vkDestroyRenderPass = NULL;
static PFN_vkCreateGraphicsPipelines real_vkCreateGraphicsPipelines = NULL;
static PFN_vkDestroyPipeline real_vkDestroyPipeline = NULL;
static PFN_vkCreateFramebuffer real_vkCreateFramebuffer = NULL;
static PFN_vkDestroyFramebuffer real_vkDestroyFramebuffer = NULL;
static PFN_vkCreateCommandPool real_vkCreateCommandPool = NULL;
static PFN_vkDestroyCommandPool real_vkDestroyCommandPool = NULL;
static PFN_vkAllocateCommandBuffers real_vkAllocateCommandBuffers = NULL;
static PFN_vkResetCommandBuffer real_vkResetCommandBuffer = NULL;
static PFN_vkBeginCommandBuffer real_vkBeginCommandBuffer = NULL;
static PFN_vkEndCommandBuffer real_vkEndCommandBuffer = NULL;
static PFN_vkCmdBeginRenderPass real_vkCmdBeginRenderPass = NULL;
static PFN_vkCmdEndRenderPass real_vkCmdEndRenderPass = NULL;
static PFN_vkCmdBindPipeline real_vkCmdBindPipeline = NULL;
static PFN_vkCmdBindDescriptorSets real_vkCmdBindDescriptorSets = NULL;
static PFN_vkCmdPushConstants real_vkCmdPushConstants = NULL;
static PFN_vkCmdSetViewport real_vkCmdSetViewport = NULL;
static PFN_vkCmdSetScissor real_vkCmdSetScissor = NULL;
static PFN_vkCmdDraw real_vkCmdDraw = NULL;
static PFN_vkCmdCopyImage real_vkCmdCopyImage = NULL;
static PFN_vkCmdPipelineBarrier real_vkCmdPipelineBarrier = NULL;
static PFN_vkCreateSemaphore real_vkCreateSemaphore = NULL;
static PFN_vkDestroySemaphore real_vkDestroySemaphore = NULL;
static PFN_vkCreateFence real_vkCreateFence = NULL;
static PFN_vkDestroyFence real_vkDestroyFence = NULL;
static PFN_vkWaitForFences real_vkWaitForFences = NULL;
static PFN_vkResetFences real_vkResetFences = NULL;

/* Device-level Vulkan state */
static VkInstance g_instance = NULL;
static VkPhysicalDevice g_phys_dev = NULL;
static VkDevice g_device = NULL;
static uint32_t g_gfx_queue_family = 0;
static VkPhysicalDeviceMemoryProperties g_mem_props;
static int g_dev_ready = 0;

static VkSampler g_linear_sampler = NULL;
static VkDescriptorSetLayout g_desc_layout = NULL;
static VkPipelineLayout g_pipe_layout = NULL;
static VkShaderModule g_vert_mod = NULL;
static VkShaderModule g_fsr_frag_mod = NULL;
static VkShaderModule g_fg_frag_mod = NULL;

/* Per-Swapchain state (4 slots so oldSwapchain + newSwapchain coexist safely during resize!) */
#define MAX_SWAPCHAIN_SLOTS 4
#define MAX_SWAP_IMAGES     12
#define CMD_RING_SIZE       8

typedef struct {
    int in_use;
    VkDevice device;
    VkSwapchainKHR swapchain;
    VkFormat format;
    uint32_t game_w;
    uint32_t game_h;
    uint32_t out_w;
    uint32_t out_h;
    int fsr_active;
    int fg_active;

    uint32_t image_count;
    VkImage real_images[MAX_SWAP_IMAGES];
    VkImageView real_views[MAX_SWAP_IMAGES];
    VkFramebuffer real_fbs[MAX_SWAP_IMAGES];
    VkSemaphore present_sems[MAX_SWAP_IMAGES];

    VkImage virtual_images[MAX_SWAP_IMAGES];
    VkDeviceMemory virtual_mems[MAX_SWAP_IMAGES];
    VkImageView virtual_views[MAX_SWAP_IMAGES];
    uint8_t virtual_layout_init[MAX_SWAP_IMAGES];

    VkImage history_img;
    VkDeviceMemory history_mem;
    VkImageView history_view;
    int has_history;

    VkRenderPass render_pass;
    VkPipeline pipe_fsr;
    VkPipeline pipe_fg;

    VkCommandPool cmd_pool;
    VkCommandBuffer cmd_ring[CMD_RING_SIZE];
    VkFence cmd_fences[CMD_RING_SIZE];
    VkSemaphore fg_acquire_sems[CMD_RING_SIZE];

    VkDescriptorPool desc_pool;
    VkDescriptorSet desc_ring[CMD_RING_SIZE];

    uint32_t pending_real_idx;
    uint32_t virtual_cursor;
    uint32_t ring_cursor;
    int64_t last_present_ns;
    int64_t smoothed_frame_ns;
    uint64_t present_counter;
} SwapchainCtx;

static SwapchainCtx g_swapchains[MAX_SWAPCHAIN_SLOTS];
static volatile int g_active_virtual_sc_count = 0;

/* -------------------------------------------------------------------------- */
/* Utility helpers                                                            */
/* -------------------------------------------------------------------------- */

static int64_t monotonic_ns(void) {
    struct timespec ts;
    ts.tv_sec = 0;
    ts.tv_nsec = 0;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

static void sleep_ns(int64_t ns) {
    if (ns <= 0) return;
    struct timespec req;
    req.tv_sec = (long)(ns / 1000000000LL);
    req.tv_nsec = (long)(ns % 1000000000LL);
    nanosleep(&req, NULL);
}

static uint32_t clamp_u32(uint32_t v, uint32_t lo, uint32_t hi) {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

static float fsr_scale_factor(int mode) {
    switch (mode) {
        case 1: return 1.30f; /* Ultra Quality */
        case 2: return 1.50f; /* Quality */
        case 3: return 1.70f; /* Balanced */
        case 4: return 2.00f; /* Performance */
        default: return 1.00f;
    }
}

static int find_memory_type(uint32_t type_bits, VkMemoryPropertyFlags props) {
    for (uint32_t i = 0; i < g_mem_props.memoryTypeCount; i++) {
        if ((type_bits & (1u << i)) &&
            (g_mem_props.memoryTypes[i].propertyFlags & props) == props) {
            return (int)i;
        }
    }
    for (uint32_t i = 0; i < g_mem_props.memoryTypeCount; i++) {
        if (type_bits & (1u << i)) return (int)i;
    }
    return -1;
}

static int detect_sm8550_soc(void) {
    char prop[128];
    const char *keys[] = {
        "ro.soc.model",
        "ro.board.platform",
        "ro.hardware.chipname",
        "ro.product.model",
        NULL
    };
    for (int i = 0; keys[i] != NULL; i++) {
        memset(prop, 0, sizeof(prop));
        if (__system_property_get(keys[i], prop) > 0) {
            if (strstr(prop, "SM8550") || strstr(prop, "kalama") ||
                strstr(prop, "SM-S918") || strstr(prop, "S918")) {
                LOGI("Detected Galaxy S23 Ultra / SM8550 platform (%s=%s)", keys[i], prop);
                return 1;
            }
        }
    }
    return 0;
}

/* -------------------------------------------------------------------------- */
/* Vulkan Resource Builders                                                   */
/* -------------------------------------------------------------------------- */

static int create_2d_image(
    VkDevice dev, uint32_t w, uint32_t h, VkFormat fmt, VkImageUsageFlags usage,
    VkImage *out_img, VkDeviceMemory *out_mem, VkImageView *out_view
) {
    VkImageCreateInfo ici;
    memset(&ici, 0, sizeof(ici));
    ici.sType = VK_STRUCTURE_TYPE_IMAGE_CREATE_INFO;
    ici.imageType = VK_IMAGE_TYPE_2D;
    ici.format = fmt;
    ici.extent.width = w;
    ici.extent.height = h;
    ici.extent.depth = 1;
    ici.mipLevels = 1;
    ici.arrayLayers = 1;
    ici.samples = VK_SAMPLE_COUNT_1_BIT;
    ici.tiling = VK_IMAGE_TILING_OPTIMAL;
    ici.usage = usage;
    ici.sharingMode = VK_SHARING_MODE_EXCLUSIVE;
    ici.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;

    if (real_vkCreateImage(dev, &ici, NULL, out_img) != VK_SUCCESS) {
        return -1;
    }

    VkMemoryRequirements req;
    memset(&req, 0, sizeof(req));
    real_vkGetImageMemoryRequirements(dev, *out_img, &req);

    int mem_idx = find_memory_type(req.memoryTypeBits, VK_MEMORY_PROPERTY_DEVICE_LOCAL_BIT);
    if (mem_idx < 0) {
        real_vkDestroyImage(dev, *out_img, NULL);
        *out_img = NULL;
        return -1;
    }

    VkMemoryAllocateInfo mai;
    memset(&mai, 0, sizeof(mai));
    mai.sType = VK_STRUCTURE_TYPE_MEMORY_ALLOCATE_INFO;
    mai.allocationSize = req.size;
    mai.memoryTypeIndex = (uint32_t)mem_idx;

    if (real_vkAllocateMemory(dev, &mai, NULL, out_mem) != VK_SUCCESS) {
        real_vkDestroyImage(dev, *out_img, NULL);
        *out_img = NULL;
        return -1;
    }

    if (real_vkBindImageMemory(dev, *out_img, *out_mem, 0) != VK_SUCCESS) {
        real_vkFreeMemory(dev, *out_mem, NULL);
        real_vkDestroyImage(dev, *out_img, NULL);
        *out_mem = NULL;
        *out_img = NULL;
        return -1;
    }

    VkImageViewCreateInfo ivci;
    memset(&ivci, 0, sizeof(ivci));
    ivci.sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO;
    ivci.image = *out_img;
    ivci.viewType = VK_IMAGE_VIEW_TYPE_2D;
    ivci.format = fmt;
    ivci.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    ivci.subresourceRange.baseMipLevel = 0;
    ivci.subresourceRange.levelCount = 1;
    ivci.subresourceRange.baseArrayLayer = 0;
    ivci.subresourceRange.layerCount = 1;

    if (real_vkCreateImageView(dev, &ivci, NULL, out_view) != VK_SUCCESS) {
        real_vkFreeMemory(dev, *out_mem, NULL);
        real_vkDestroyImage(dev, *out_img, NULL);
        *out_mem = NULL;
        *out_img = NULL;
        return -1;
    }

    return 0;
}

static VkPipeline create_fullscreen_pipeline(VkDevice dev, VkRenderPass rp, VkShaderModule frag_mod) {
    VkPipelineShaderStageCreateInfo stages[2];
    memset(stages, 0, sizeof(stages));
    stages[0].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    stages[0].stage = VK_SHADER_STAGE_VERTEX_BIT;
    stages[0].module = g_vert_mod;
    stages[0].pName = "main";

    stages[1].sType = VK_STRUCTURE_TYPE_PIPELINE_SHADER_STAGE_CREATE_INFO;
    stages[1].stage = VK_SHADER_STAGE_FRAGMENT_BIT;
    stages[1].module = frag_mod;
    stages[1].pName = "main";

    VkPipelineVertexInputStateCreateInfo vi;
    memset(&vi, 0, sizeof(vi));
    vi.sType = VK_STRUCTURE_TYPE_PIPELINE_VERTEX_INPUT_STATE_CREATE_INFO;

    VkPipelineInputAssemblyStateCreateInfo ia;
    memset(&ia, 0, sizeof(ia));
    ia.sType = VK_STRUCTURE_TYPE_PIPELINE_INPUT_ASSEMBLY_STATE_CREATE_INFO;
    ia.topology = VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST;

    VkPipelineViewportStateCreateInfo vp;
    memset(&vp, 0, sizeof(vp));
    vp.sType = VK_STRUCTURE_TYPE_PIPELINE_VIEWPORT_STATE_CREATE_INFO;
    vp.viewportCount = 1;
    vp.scissorCount = 1;

    VkPipelineRasterizationStateCreateInfo rs;
    memset(&rs, 0, sizeof(rs));
    rs.sType = VK_STRUCTURE_TYPE_PIPELINE_RASTERIZATION_STATE_CREATE_INFO;
    rs.polygonMode = VK_POLYGON_MODE_FILL;
    rs.cullMode = VK_CULL_MODE_NONE;
    rs.frontFace = VK_FRONT_FACE_COUNTER_CLOCKWISE;
    rs.lineWidth = 1.0f;

    VkPipelineMultisampleStateCreateInfo ms;
    memset(&ms, 0, sizeof(ms));
    ms.sType = VK_STRUCTURE_TYPE_PIPELINE_MULTISAMPLE_STATE_CREATE_INFO;
    ms.rasterizationSamples = VK_SAMPLE_COUNT_1_BIT;

    VkPipelineColorBlendAttachmentState cba;
    memset(&cba, 0, sizeof(cba));
    cba.colorWriteMask = VK_COLOR_COMPONENT_R_BIT | VK_COLOR_COMPONENT_G_BIT |
                         VK_COLOR_COMPONENT_B_BIT | VK_COLOR_COMPONENT_A_BIT;

    VkPipelineColorBlendStateCreateInfo cb;
    memset(&cb, 0, sizeof(cb));
    cb.sType = VK_STRUCTURE_TYPE_PIPELINE_COLOR_BLEND_STATE_CREATE_INFO;
    cb.attachmentCount = 1;
    cb.pAttachments = &cba;

    VkDynamicState dyn_states[2] = { VK_DYNAMIC_STATE_VIEWPORT, VK_DYNAMIC_STATE_SCISSOR };
    VkPipelineDynamicStateCreateInfo ds;
    memset(&ds, 0, sizeof(ds));
    ds.sType = VK_STRUCTURE_TYPE_PIPELINE_DYNAMIC_STATE_CREATE_INFO;
    ds.dynamicStateCount = 2;
    ds.pDynamicStates = dyn_states;

    VkGraphicsPipelineCreateInfo gpci;
    memset(&gpci, 0, sizeof(gpci));
    gpci.sType = VK_STRUCTURE_TYPE_GRAPHICS_PIPELINE_CREATE_INFO;
    gpci.stageCount = 2;
    gpci.pStages = stages;
    gpci.pVertexInputState = &vi;
    gpci.pInputAssemblyState = &ia;
    gpci.pViewportState = &vp;
    gpci.pRasterizationState = &rs;
    gpci.pMultisampleState = &ms;
    gpci.pColorBlendState = &cb;
    gpci.pDynamicState = &ds;
    gpci.layout = g_pipe_layout;
    gpci.renderPass = rp;
    gpci.subpass = 0;

    VkPipeline pipe = NULL;
    if (real_vkCreateGraphicsPipelines(dev, NULL, 1, &gpci, NULL, &pipe) != VK_SUCCESS) {
        return NULL;
    }
    return pipe;
}

static void destroy_swapchain_ctx_locked(SwapchainCtx *sc) {
    if (!sc || !sc->in_use) return;
    VkDevice dev = sc->device;
    if (dev && real_vkDeviceWaitIdle) {
        real_vkDeviceWaitIdle(dev);
    }
    for (uint32_t i = 0; i < sc->image_count; i++) {
        if (sc->real_fbs[i]) real_vkDestroyFramebuffer(dev, sc->real_fbs[i], NULL);
        if (sc->real_views[i]) real_vkDestroyImageView(dev, sc->real_views[i], NULL);
        if (sc->present_sems[i]) real_vkDestroySemaphore(dev, sc->present_sems[i], NULL);
        if (sc->virtual_views[i]) real_vkDestroyImageView(dev, sc->virtual_views[i], NULL);
        if (sc->virtual_images[i]) real_vkDestroyImage(dev, sc->virtual_images[i], NULL);
        if (sc->virtual_mems[i]) real_vkFreeMemory(dev, sc->virtual_mems[i], NULL);
    }
    if (sc->history_view) real_vkDestroyImageView(dev, sc->history_view, NULL);
    if (sc->history_img) real_vkDestroyImage(dev, sc->history_img, NULL);
    if (sc->history_mem) real_vkFreeMemory(dev, sc->history_mem, NULL);

    for (int i = 0; i < CMD_RING_SIZE; i++) {
        if (sc->cmd_fences[i]) real_vkDestroyFence(dev, sc->cmd_fences[i], NULL);
        if (sc->fg_acquire_sems[i]) real_vkDestroySemaphore(dev, sc->fg_acquire_sems[i], NULL);
    }
    if (sc->pipe_fg) real_vkDestroyPipeline(dev, sc->pipe_fg, NULL);
    if (sc->pipe_fsr) real_vkDestroyPipeline(dev, sc->pipe_fsr, NULL);
    if (sc->render_pass) real_vkDestroyRenderPass(dev, sc->render_pass, NULL);
    if (sc->desc_pool) real_vkDestroyDescriptorPool(dev, sc->desc_pool, NULL);
    if (sc->cmd_pool) real_vkDestroyCommandPool(dev, sc->cmd_pool, NULL);

    memset(sc, 0, sizeof(*sc));
    if (g_active_virtual_sc_count > 0) {
        g_active_virtual_sc_count--;
    }
}

static SwapchainCtx *find_swapchain_ctx(VkSwapchainKHR swapchain) {
    if (!swapchain) return NULL;
    for (int i = 0; i < MAX_SWAPCHAIN_SLOTS; i++) {
        if (g_swapchains[i].in_use && g_swapchains[i].swapchain == swapchain) {
            return &g_swapchains[i];
        }
    }
    return NULL;
}

static int is_virtual_image(VkImage img, SwapchainCtx **out_sc, uint32_t *out_idx) {
    if (!img || g_active_virtual_sc_count <= 0) return 0;
    for (int s = 0; s < MAX_SWAPCHAIN_SLOTS; s++) {
        SwapchainCtx *sc = &g_swapchains[s];
        if (!sc->in_use) continue;
        for (uint32_t i = 0; i < sc->image_count; i++) {
            if (sc->virtual_images[i] == img) {
                if (out_sc) *out_sc = sc;
                if (out_idx) *out_idx = i;
                return 1;
            }
        }
    }
    return 0;
}

static void update_desc_pair(VkDevice dev, VkDescriptorSet dset, VkImageView curr_view, VkImageView prev_view) {
    VkDescriptorImageInfo infos[2];
    memset(infos, 0, sizeof(infos));
    infos[0].sampler = g_linear_sampler;
    infos[0].imageView = curr_view;
    infos[0].imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;

    infos[1].sampler = g_linear_sampler;
    infos[1].imageView = prev_view;
    infos[1].imageLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;

    VkWriteDescriptorSet writes[2];
    memset(writes, 0, sizeof(writes));
    for (int i = 0; i < 2; i++) {
        writes[i].sType = VK_STRUCTURE_TYPE_WRITE_DESCRIPTOR_SET;
        writes[i].dstSet = dset;
        writes[i].dstBinding = (uint32_t)i;
        writes[i].descriptorCount = 1;
        writes[i].descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
        writes[i].pImageInfo = &infos[i];
    }
    real_vkUpdateDescriptorSets(dev, 2, writes, 0, NULL);
}

static void record_fullscreen_pass(
    VkCommandBuffer cmd, SwapchainCtx *sc, uint32_t real_idx,
    VkPipeline pipe, VkDescriptorSet dset, float easu_on
) {
    VkRenderPassBeginInfo rpbi;
    memset(&rpbi, 0, sizeof(rpbi));
    rpbi.sType = VK_STRUCTURE_TYPE_RENDER_PASS_BEGIN_INFO;
    rpbi.renderPass = sc->render_pass;
    rpbi.framebuffer = sc->real_fbs[real_idx];
    rpbi.renderArea.extent.width = sc->out_w;
    rpbi.renderArea.extent.height = sc->out_h;

    real_vkCmdBeginRenderPass(cmd, &rpbi, VK_SUBPASS_CONTENTS_INLINE);

    VkViewport vp;
    vp.x = 0.0f;
    vp.y = 0.0f;
    vp.width = (float)sc->out_w;
    vp.height = (float)sc->out_h;
    vp.minDepth = 0.0f;
    vp.maxDepth = 1.0f;
    real_vkCmdSetViewport(cmd, 0, 1, &vp);

    VkRect2D scis;
    scis.offset.x = 0;
    scis.offset.y = 0;
    scis.extent.width = sc->out_w;
    scis.extent.height = sc->out_h;
    real_vkCmdSetScissor(cmd, 0, 1, &scis);

    real_vkCmdBindPipeline(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, pipe);
    real_vkCmdBindDescriptorSets(cmd, VK_PIPELINE_BIND_POINT_GRAPHICS, g_pipe_layout, 0, 1, &dset, 0, NULL);

    FsrFgPushConsts pc;
    pc.inSize[0] = (float)sc->game_w;
    pc.inSize[1] = (float)sc->game_h;
    pc.invInSize[0] = 1.0f / (float)sc->game_w;
    pc.invInSize[1] = 1.0f / (float)sc->game_h;
    pc.outSize[0] = (float)sc->out_w;
    pc.outSize[1] = (float)sc->out_h;
    pc.invOutSize[0] = 1.0f / (float)sc->out_w;
    pc.invOutSize[1] = 1.0f / (float)sc->out_h;
    pc.rcasStrength = g_rcas_sharpness;
    pc.easuEnabled = easu_on;
    pc.motionScale = 1.0f;
    pc.pad0 = 0.0f;

    real_vkCmdPushConstants(cmd, g_pipe_layout, VK_SHADER_STAGE_FRAGMENT_BIT, 0, sizeof(pc), &pc);
    real_vkCmdDraw(cmd, 3, 1, 0, 0);
    real_vkCmdEndRenderPass(cmd);
}

/* -------------------------------------------------------------------------- */
/* Hooked Vulkan Entrypoints                                                  */
/* -------------------------------------------------------------------------- */

static PFN_vkVoidFunction lookup_hook_proc(const char *name);

static VkResult hook_vkCreateInstance(
    const VkInstanceCreateInfo *pCreateInfo,
    const VkAllocationCallbacks *pAllocator,
    VkInstance *pInstance
) {
    VkResult res = real_vkCreateInstance(pCreateInfo, pAllocator, pInstance);
    if (res == VK_SUCCESS && pInstance && *pInstance) {
        g_instance = *pInstance;
        real_vkCreateDevice = (PFN_vkCreateDevice)real_vkGetInstanceProcAddr(g_instance, "vkCreateDevice");
        real_vkGetDeviceProcAddr = (PFN_vkGetDeviceProcAddr)real_vkGetInstanceProcAddr(g_instance, "vkGetDeviceProcAddr");
        real_vkGetPhysicalDeviceSurfaceCapabilitiesKHR =
            (PFN_vkGetPhysicalDeviceSurfaceCapabilitiesKHR)real_vkGetInstanceProcAddr(g_instance, "vkGetPhysicalDeviceSurfaceCapabilitiesKHR");
        real_vkGetPhysicalDeviceMemoryProperties =
            (PFN_vkGetPhysicalDeviceMemoryProperties)real_vkGetInstanceProcAddr(g_instance, "vkGetPhysicalDeviceMemoryProperties");
        real_vkGetPhysicalDeviceQueueFamilyProperties =
            (PFN_vkGetPhysicalDeviceQueueFamilyProperties)real_vkGetInstanceProcAddr(g_instance, "vkGetPhysicalDeviceQueueFamilyProperties");
    }
    return res;
}

static VkResult hook_vkCreateDevice(
    VkPhysicalDevice physicalDevice,
    const VkDeviceCreateInfo *pCreateInfo,
    const VkAllocationCallbacks *pAllocator,
    VkDevice *pDevice
) {
    VkResult res = real_vkCreateDevice(physicalDevice, pCreateInfo, pAllocator, pDevice);
    if (res != VK_SUCCESS || !pDevice || !*pDevice) {
        return res;
    }

    VkDevice dev = *pDevice;
    g_phys_dev = physicalDevice;
    g_device = dev;
    g_dev_ready = 0;

    if (pCreateInfo && pCreateInfo->queueCreateInfoCount > 0 && pCreateInfo->pQueueCreateInfos) {
        g_gfx_queue_family = pCreateInfo->pQueueCreateInfos[0].queueFamilyIndex;
        if (real_vkGetPhysicalDeviceQueueFamilyProperties) {
            uint32_t qcount = 0;
            real_vkGetPhysicalDeviceQueueFamilyProperties(physicalDevice, &qcount, NULL);
            if (qcount > 0 && qcount <= 16) {
                VkQueueFamilyProperties qprops[16];
                real_vkGetPhysicalDeviceQueueFamilyProperties(physicalDevice, &qcount, qprops);
                for (uint32_t i = 0; i < pCreateInfo->queueCreateInfoCount; i++) {
                    uint32_t qf = pCreateInfo->pQueueCreateInfos[i].queueFamilyIndex;
                    if (qf < qcount && (qprops[qf].queueFlags & VK_QUEUE_GRAPHICS_BIT)) {
                        g_gfx_queue_family = qf;
                        break;
                    }
                }
            }
        }
    }

    if (real_vkGetPhysicalDeviceMemoryProperties) {
        real_vkGetPhysicalDeviceMemoryProperties(physicalDevice, &g_mem_props);
    }

    if (!real_vkGetDeviceProcAddr && g_instance && real_vkGetInstanceProcAddr) {
        real_vkGetDeviceProcAddr = (PFN_vkGetDeviceProcAddr)real_vkGetInstanceProcAddr(g_instance, "vkGetDeviceProcAddr");
    }
    if (!real_vkGetDeviceProcAddr) {
        LOGW("vkGetDeviceProcAddr unavailable; FSR/FG disabled");
        return res;
    }

    int missing_procs = 0;
#define RESOLVE_DEV(fn) do { \
    real_##fn = (PFN_##fn)real_vkGetDeviceProcAddr(dev, #fn); \
    if (!real_##fn && g_instance && real_vkGetInstanceProcAddr) { \
        real_##fn = (PFN_##fn)real_vkGetInstanceProcAddr(g_instance, #fn); \
    } \
    if (!real_##fn) { missing_procs++; } \
} while (0)
    RESOLVE_DEV(vkDestroyDevice);
    RESOLVE_DEV(vkGetDeviceQueue);
    RESOLVE_DEV(vkCreateSwapchainKHR);
    RESOLVE_DEV(vkDestroySwapchainKHR);
    RESOLVE_DEV(vkGetSwapchainImagesKHR);
    RESOLVE_DEV(vkAcquireNextImageKHR);
    RESOLVE_DEV(vkQueueSubmit);
    RESOLVE_DEV(vkQueuePresentKHR);
    RESOLVE_DEV(vkDeviceWaitIdle);
    RESOLVE_DEV(vkCreateImage);
    RESOLVE_DEV(vkDestroyImage);
    RESOLVE_DEV(vkGetImageMemoryRequirements);
    RESOLVE_DEV(vkAllocateMemory);
    RESOLVE_DEV(vkFreeMemory);
    RESOLVE_DEV(vkBindImageMemory);
    RESOLVE_DEV(vkCreateImageView);
    RESOLVE_DEV(vkDestroyImageView);
    RESOLVE_DEV(vkCreateSampler);
    RESOLVE_DEV(vkDestroySampler);
    RESOLVE_DEV(vkCreateShaderModule);
    RESOLVE_DEV(vkDestroyShaderModule);
    RESOLVE_DEV(vkCreateDescriptorSetLayout);
    RESOLVE_DEV(vkDestroyDescriptorSetLayout);
    RESOLVE_DEV(vkCreateDescriptorPool);
    RESOLVE_DEV(vkDestroyDescriptorPool);
    RESOLVE_DEV(vkAllocateDescriptorSets);
    RESOLVE_DEV(vkUpdateDescriptorSets);
    RESOLVE_DEV(vkCreatePipelineLayout);
    RESOLVE_DEV(vkDestroyPipelineLayout);
    RESOLVE_DEV(vkCreateRenderPass);
    RESOLVE_DEV(vkDestroyRenderPass);
    RESOLVE_DEV(vkCreateGraphicsPipelines);
    RESOLVE_DEV(vkDestroyPipeline);
    RESOLVE_DEV(vkCreateFramebuffer);
    RESOLVE_DEV(vkDestroyFramebuffer);
    RESOLVE_DEV(vkCreateCommandPool);
    RESOLVE_DEV(vkDestroyCommandPool);
    RESOLVE_DEV(vkAllocateCommandBuffers);
    RESOLVE_DEV(vkResetCommandBuffer);
    RESOLVE_DEV(vkBeginCommandBuffer);
    RESOLVE_DEV(vkEndCommandBuffer);
    RESOLVE_DEV(vkCmdBeginRenderPass);
    RESOLVE_DEV(vkCmdEndRenderPass);
    RESOLVE_DEV(vkCmdBindPipeline);
    RESOLVE_DEV(vkCmdBindDescriptorSets);
    RESOLVE_DEV(vkCmdPushConstants);
    RESOLVE_DEV(vkCmdSetViewport);
    RESOLVE_DEV(vkCmdSetScissor);
    RESOLVE_DEV(vkCmdDraw);
    RESOLVE_DEV(vkCmdCopyImage);
    RESOLVE_DEV(vkCmdPipelineBarrier);
    RESOLVE_DEV(vkCreateSemaphore);
    RESOLVE_DEV(vkDestroySemaphore);
    RESOLVE_DEV(vkCreateFence);
    RESOLVE_DEV(vkDestroyFence);
    RESOLVE_DEV(vkWaitForFences);
    RESOLVE_DEV(vkResetFences);
#undef RESOLVE_DEV

    if (missing_procs > 0) {
        LOGW("Missing %d Vulkan device procs; FSR/FG disabled", missing_procs);
        return res;
    }

    /* Create shared sampler, descriptor set layout, pipeline layout, and SPIR-V shader modules */
    VkSamplerCreateInfo sci;
    memset(&sci, 0, sizeof(sci));
    sci.sType = VK_STRUCTURE_TYPE_SAMPLER_CREATE_INFO;
    sci.magFilter = VK_FILTER_LINEAR;
    sci.minFilter = VK_FILTER_LINEAR;
    sci.mipmapMode = VK_SAMPLER_MIPMAP_MODE_NEAREST;
    sci.addressModeU = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
    sci.addressModeV = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
    sci.addressModeW = VK_SAMPLER_ADDRESS_MODE_CLAMP_TO_EDGE;
    sci.maxLod = 0.0f;
    if (real_vkCreateSampler(dev, &sci, NULL, &g_linear_sampler) != VK_SUCCESS) {
        LOGW("Failed to create FSR/FG sampler");
        return res;
    }

    VkDescriptorSetLayoutBinding bindings[2];
    memset(bindings, 0, sizeof(bindings));
    for (int i = 0; i < 2; i++) {
        bindings[i].binding = (uint32_t)i;
        bindings[i].descriptorType = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
        bindings[i].descriptorCount = 1;
        bindings[i].stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT;
    }
    VkDescriptorSetLayoutCreateInfo dslci;
    memset(&dslci, 0, sizeof(dslci));
    dslci.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_LAYOUT_CREATE_INFO;
    dslci.bindingCount = 2;
    dslci.pBindings = bindings;
    if (real_vkCreateDescriptorSetLayout(dev, &dslci, NULL, &g_desc_layout) != VK_SUCCESS) {
        LOGW("Failed to create FSR/FG descriptor layout");
        return res;
    }

    VkPushConstantRange pcr;
    pcr.stageFlags = VK_SHADER_STAGE_FRAGMENT_BIT;
    pcr.offset = 0;
    pcr.size = sizeof(FsrFgPushConsts);

    VkPipelineLayoutCreateInfo plci;
    memset(&plci, 0, sizeof(plci));
    plci.sType = VK_STRUCTURE_TYPE_PIPELINE_LAYOUT_CREATE_INFO;
    plci.setLayoutCount = 1;
    plci.pSetLayouts = &g_desc_layout;
    plci.pushConstantRangeCount = 1;
    plci.pPushConstantRanges = &pcr;
    if (real_vkCreatePipelineLayout(dev, &plci, NULL, &g_pipe_layout) != VK_SUCCESS) {
        LOGW("Failed to create FSR/FG pipeline layout");
        return res;
    }

    VkShaderModuleCreateInfo smci;
    memset(&smci, 0, sizeof(smci));
    smci.sType = VK_STRUCTURE_TYPE_SHADER_MODULE_CREATE_INFO;

    smci.codeSize = sizeof(kFullscreenVertSpirv);
    smci.pCode = kFullscreenVertSpirv;
    if (real_vkCreateShaderModule(dev, &smci, NULL, &g_vert_mod) != VK_SUCCESS) {
        LOGW("Failed to create fullscreen vertex shader");
        return res;
    }

    smci.codeSize = sizeof(kFsr1EasuRcasFragSpirv);
    smci.pCode = kFsr1EasuRcasFragSpirv;
    if (real_vkCreateShaderModule(dev, &smci, NULL, &g_fsr_frag_mod) != VK_SUCCESS) {
        LOGW("Failed to create FSR 1.0 EASU+RCAS shader");
        return res;
    }

    smci.codeSize = sizeof(kFgMotionFsrFragSpirv);
    smci.pCode = kFgMotionFsrFragSpirv;
    if (real_vkCreateShaderModule(dev, &smci, NULL, &g_fg_frag_mod) != VK_SUCCESS) {
        LOGW("Failed to create Motion FrameGen shader");
        return res;
    }

    g_dev_ready = 1;
    LOGI("Vulkan FSR 1.0 + FrameGen GPU modules ready on VkDevice=%p (queueFamily=%u)",
         (void *)dev, g_gfx_queue_family);
    return res;
}

static void hook_vkDestroyDevice(VkDevice device, const VkAllocationCallbacks *pAllocator) {
    pthread_mutex_lock(&g_lock);
    for (int i = 0; i < MAX_SWAPCHAIN_SLOTS; i++) {
        if (g_swapchains[i].in_use && g_swapchains[i].device == device) {
            destroy_swapchain_ctx_locked(&g_swapchains[i]);
        }
    }
    if (device == g_device) {
        if (g_fg_frag_mod) real_vkDestroyShaderModule(device, g_fg_frag_mod, NULL);
        if (g_fsr_frag_mod) real_vkDestroyShaderModule(device, g_fsr_frag_mod, NULL);
        if (g_vert_mod) real_vkDestroyShaderModule(device, g_vert_mod, NULL);
        if (g_pipe_layout) real_vkDestroyPipelineLayout(device, g_pipe_layout, NULL);
        if (g_desc_layout) real_vkDestroyDescriptorSetLayout(device, g_desc_layout, NULL);
        if (g_linear_sampler) real_vkDestroySampler(device, g_linear_sampler, NULL);
        g_fg_frag_mod = NULL;
        g_fsr_frag_mod = NULL;
        g_vert_mod = NULL;
        g_pipe_layout = NULL;
        g_desc_layout = NULL;
        g_linear_sampler = NULL;
        g_device = NULL;
        g_dev_ready = 0;
    }
    pthread_mutex_unlock(&g_lock);
    if (real_vkDestroyDevice) {
        real_vkDestroyDevice(device, pAllocator);
    }
}

static VkResult hook_vkCreateRenderPass(
    VkDevice device,
    const VkRenderPassCreateInfo *pCreateInfo,
    const VkAllocationCallbacks *pAllocator,
    VkRenderPass *pRenderPass
) {
    if (g_dev_ready && (g_fsr_mode > 0 || g_fg_mode > 0) &&
        pCreateInfo && pCreateInfo->attachmentCount == 1 && pCreateInfo->pAttachments &&
        pCreateInfo->pAttachments[0].finalLayout == VK_IMAGE_LAYOUT_PRESENT_SRC_KHR) {
        VkAttachmentDescription att = pCreateInfo->pAttachments[0];
        if (att.initialLayout == VK_IMAGE_LAYOUT_PRESENT_SRC_KHR) {
            att.initialLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
        }
        att.finalLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;

        VkRenderPassCreateInfo rpci = *pCreateInfo;
        rpci.pAttachments = &att;
        return real_vkCreateRenderPass(device, &rpci, pAllocator, pRenderPass);
    }
    return real_vkCreateRenderPass(device, pCreateInfo, pAllocator, pRenderPass);
}

static void hook_vkCmdPipelineBarrier(
    VkCommandBuffer commandBuffer,
    VkPipelineStageFlags srcStageMask,
    VkPipelineStageFlags dstStageMask,
    VkDependencyFlags dependencyFlags,
    uint32_t memoryBarrierCount,
    const VkMemoryBarrier *pMemoryBarriers,
    uint32_t bufferMemoryBarrierCount,
    const VkBufferMemoryBarrier *pBufferMemoryBarriers,
    uint32_t imageMemoryBarrierCount,
    const VkImageMemoryBarrier *pImageMemoryBarriers
) {
    if (g_active_virtual_sc_count > 0 && imageMemoryBarrierCount > 0 &&
        imageMemoryBarrierCount <= 16 && pImageMemoryBarriers) {
        int patched = 0;
        VkImageMemoryBarrier local_barriers[16];
        for (uint32_t i = 0; i < imageMemoryBarrierCount; i++) {
            local_barriers[i] = pImageMemoryBarriers[i];
            SwapchainCtx *sc = NULL;
            uint32_t v_idx = 0;
            if (is_virtual_image(local_barriers[i].image, &sc, &v_idx)) {
                if (local_barriers[i].oldLayout == VK_IMAGE_LAYOUT_PRESENT_SRC_KHR) {
                    local_barriers[i].oldLayout = sc->virtual_layout_init[v_idx]
                        ? VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL
                        : VK_IMAGE_LAYOUT_UNDEFINED;
                    patched = 1;
                }
                if (local_barriers[i].newLayout == VK_IMAGE_LAYOUT_PRESENT_SRC_KHR) {
                    local_barriers[i].newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
                    local_barriers[i].dstAccessMask |= VK_ACCESS_SHADER_READ_BIT;
                    dstStageMask |= VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT;
                    sc->virtual_layout_init[v_idx] = 1;
                    patched = 1;
                } else if (local_barriers[i].newLayout != VK_IMAGE_LAYOUT_UNDEFINED) {
                    sc->virtual_layout_init[v_idx] = 1;
                }
            }
        }
        if (patched) {
            real_vkCmdPipelineBarrier(
                commandBuffer, srcStageMask, dstStageMask, dependencyFlags,
                memoryBarrierCount, pMemoryBarriers,
                bufferMemoryBarrierCount, pBufferMemoryBarriers,
                imageMemoryBarrierCount, local_barriers
            );
            return;
        }
    }
    real_vkCmdPipelineBarrier(
        commandBuffer, srcStageMask, dstStageMask, dependencyFlags,
        memoryBarrierCount, pMemoryBarriers,
        bufferMemoryBarrierCount, pBufferMemoryBarriers,
        imageMemoryBarrierCount, pImageMemoryBarriers
    );
}

static VkResult hook_vkCreateSwapchainKHR(
    VkDevice device,
    const VkSwapchainCreateInfoKHR *pCreateInfo,
    const VkAllocationCallbacks *pAllocator,
    VkSwapchainKHR *pSwapchain
) {
    if (!g_dev_ready || (g_fsr_mode <= 0 && g_fg_mode <= 0) || !pCreateInfo || !pSwapchain) {
        return real_vkCreateSwapchainKHR(device, pCreateInfo, pAllocator, pSwapchain);
    }

    uint32_t game_w = pCreateInfo->imageExtent.width;
    uint32_t game_h = pCreateInfo->imageExtent.height;
    if (game_w < 64 || game_h < 64) {
        return real_vkCreateSwapchainKHR(device, pCreateInfo, pAllocator, pSwapchain);
    }

    VkSurfaceCapabilitiesKHR caps;
    memset(&caps, 0, sizeof(caps));
    int have_caps = 0;
    if (real_vkGetPhysicalDeviceSurfaceCapabilitiesKHR && g_phys_dev && pCreateInfo->surface) {
        if (real_vkGetPhysicalDeviceSurfaceCapabilitiesKHR(g_phys_dev, pCreateInfo->surface, &caps) == VK_SUCCESS) {
            have_caps = 1;
        }
    }

    uint32_t out_w = game_w;
    uint32_t out_h = game_h;
    if (g_fsr_mode > 0) {
        uint32_t target_w = g_target_out_w;
        uint32_t target_h = g_target_out_h;
        if (target_w > 0 && target_h > 0 && ((game_w < game_h) != (target_w < target_h))) {
            uint32_t tmp = target_w;
            target_w = target_h;
            target_h = tmp;
        }
        if (target_w >= game_w && target_h >= game_h) {
            out_w = target_w;
            out_h = target_h;
        } else {
            float scale = fsr_scale_factor(g_fsr_mode);
            out_w = ((uint32_t)((float)game_w * scale + 0.5f)) & ~1u;
            out_h = ((uint32_t)((float)game_h * scale + 0.5f)) & ~1u;
        }
    }
    if (have_caps) {
        out_w = clamp_u32(out_w, caps.minImageExtent.width, caps.maxImageExtent.width);
        out_h = clamp_u32(out_h, caps.minImageExtent.height, caps.maxImageExtent.height);
    }

    VkSwapchainCreateInfoKHR real_ci = *pCreateInfo;
    real_ci.imageExtent.width = out_w;
    real_ci.imageExtent.height = out_h;
    uint32_t want_imgs = (g_fg_mode > 0) ? 4u : 3u;
    if (real_ci.minImageCount < want_imgs) {
        real_ci.minImageCount = want_imgs;
    }
    if (have_caps) {
        if (real_ci.minImageCount < caps.minImageCount) {
            real_ci.minImageCount = caps.minImageCount;
        }
        if (caps.maxImageCount > 0 && real_ci.minImageCount > caps.maxImageCount) {
            real_ci.minImageCount = caps.maxImageCount;
        }
        real_ci.imageUsage = (pCreateInfo->imageUsage | VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT) & caps.supportedUsageFlags;
    } else {
        real_ci.imageUsage = pCreateInfo->imageUsage | VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT;
    }

    VkResult res = real_vkCreateSwapchainKHR(device, &real_ci, pAllocator, pSwapchain);
    if (res != VK_SUCCESS || !*pSwapchain) {
        return res;
    }

    pthread_mutex_lock(&g_lock);
    SwapchainCtx *sc = NULL;
    for (int i = 0; i < MAX_SWAPCHAIN_SLOTS; i++) {
        if (!g_swapchains[i].in_use) {
            sc = &g_swapchains[i];
            break;
        }
    }
    if (!sc) {
        pthread_mutex_unlock(&g_lock);
        LOGW("No free SwapchainCtx slot; running passthrough");
        return res;
    }

    memset(sc, 0, sizeof(*sc));
    sc->in_use = 1;
    sc->device = device;
    sc->swapchain = *pSwapchain;
    sc->format = real_ci.imageFormat;
    sc->game_w = game_w;
    sc->game_h = game_h;
    sc->out_w = out_w;
    sc->out_h = out_h;
    sc->fsr_active = (g_fsr_mode > 0) ? 1 : 0;
    sc->fg_active = (g_fg_mode > 0) ? 1 : 0;
    sc->smoothed_frame_ns = 16666667LL;
    g_active_virtual_sc_count++;

    uint32_t img_count = 0;
    if (real_vkGetSwapchainImagesKHR(device, *pSwapchain, &img_count, NULL) != VK_SUCCESS ||
        img_count == 0 || img_count > MAX_SWAP_IMAGES) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }
    sc->image_count = img_count;
    if (real_vkGetSwapchainImagesKHR(device, *pSwapchain, &sc->image_count, sc->real_images) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    /* RenderPass outputting directly to real swapchain PRESENT_SRC_KHR */
    VkAttachmentDescription att;
    memset(&att, 0, sizeof(att));
    att.format = sc->format;
    att.samples = VK_SAMPLE_COUNT_1_BIT;
    att.loadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    att.storeOp = VK_ATTACHMENT_STORE_OP_STORE;
    att.stencilLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE;
    att.stencilStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE;
    att.initialLayout = VK_IMAGE_LAYOUT_UNDEFINED;
    att.finalLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR;

    VkAttachmentReference color_ref;
    color_ref.attachment = 0;
    color_ref.layout = VK_IMAGE_LAYOUT_COLOR_ATTACHMENT_OPTIMAL;

    VkSubpassDescription subpass;
    memset(&subpass, 0, sizeof(subpass));
    subpass.pipelineBindPoint = VK_PIPELINE_BIND_POINT_GRAPHICS;
    subpass.colorAttachmentCount = 1;
    subpass.pColorAttachments = &color_ref;

    VkSubpassDependency dep;
    memset(&dep, 0, sizeof(dep));
    dep.srcSubpass = VK_SUBPASS_EXTERNAL;
    dep.dstSubpass = 0;
    dep.srcStageMask = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT | VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    dep.dstStageMask = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    dep.srcAccessMask = 0;
    dep.dstAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;

    VkRenderPassCreateInfo rpci;
    memset(&rpci, 0, sizeof(rpci));
    rpci.sType = VK_STRUCTURE_TYPE_RENDER_PASS_CREATE_INFO;
    rpci.attachmentCount = 1;
    rpci.pAttachments = &att;
    rpci.subpassCount = 1;
    rpci.pSubpasses = &subpass;
    rpci.dependencyCount = 1;
    rpci.pDependencies = &dep;

    if (real_vkCreateRenderPass(device, &rpci, NULL, &sc->render_pass) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    sc->pipe_fsr = create_fullscreen_pipeline(device, sc->render_pass, g_fsr_frag_mod);
    if (!sc->pipe_fsr) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }
    if (sc->fg_active) {
        sc->pipe_fg = create_fullscreen_pipeline(device, sc->render_pass, g_fg_frag_mod);
        if (!sc->pipe_fg) {
            sc->fg_active = 0;
        }
    }

    VkSemaphoreCreateInfo sem_ci;
    memset(&sem_ci, 0, sizeof(sem_ci));
    sem_ci.sType = VK_STRUCTURE_TYPE_SEMAPHORE_CREATE_INFO;

    VkImageUsageFlags virt_usage = pCreateInfo->imageUsage |
        VK_IMAGE_USAGE_COLOR_ATTACHMENT_BIT |
        VK_IMAGE_USAGE_SAMPLED_BIT |
        VK_IMAGE_USAGE_TRANSFER_SRC_BIT |
        VK_IMAGE_USAGE_TRANSFER_DST_BIT;

    for (uint32_t i = 0; i < sc->image_count; i++) {
        VkImageViewCreateInfo ivci;
        memset(&ivci, 0, sizeof(ivci));
        ivci.sType = VK_STRUCTURE_TYPE_IMAGE_VIEW_CREATE_INFO;
        ivci.image = sc->real_images[i];
        ivci.viewType = VK_IMAGE_VIEW_TYPE_2D;
        ivci.format = sc->format;
        ivci.subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
        ivci.subresourceRange.levelCount = 1;
        ivci.subresourceRange.layerCount = 1;
        if (real_vkCreateImageView(device, &ivci, NULL, &sc->real_views[i]) != VK_SUCCESS) {
            destroy_swapchain_ctx_locked(sc);
            pthread_mutex_unlock(&g_lock);
            return res;
        }

        VkFramebufferCreateInfo fbci;
        memset(&fbci, 0, sizeof(fbci));
        fbci.sType = VK_STRUCTURE_TYPE_FRAMEBUFFER_CREATE_INFO;
        fbci.renderPass = sc->render_pass;
        fbci.attachmentCount = 1;
        fbci.pAttachments = &sc->real_views[i];
        fbci.width = sc->out_w;
        fbci.height = sc->out_h;
        fbci.layers = 1;
        if (real_vkCreateFramebuffer(device, &fbci, NULL, &sc->real_fbs[i]) != VK_SUCCESS) {
            destroy_swapchain_ctx_locked(sc);
            pthread_mutex_unlock(&g_lock);
            return res;
        }

        if (real_vkCreateSemaphore(device, &sem_ci, NULL, &sc->present_sems[i]) != VK_SUCCESS) {
            destroy_swapchain_ctx_locked(sc);
            pthread_mutex_unlock(&g_lock);
            return res;
        }

        if (create_2d_image(device, sc->game_w, sc->game_h, sc->format, virt_usage,
                            &sc->virtual_images[i], &sc->virtual_mems[i], &sc->virtual_views[i]) != 0) {
            destroy_swapchain_ctx_locked(sc);
            pthread_mutex_unlock(&g_lock);
            return res;
        }
    }

    if (sc->fg_active) {
        if (create_2d_image(device, sc->game_w, sc->game_h, sc->format,
                            VK_IMAGE_USAGE_SAMPLED_BIT | VK_IMAGE_USAGE_TRANSFER_DST_BIT,
                            &sc->history_img, &sc->history_mem, &sc->history_view) != 0) {
            sc->fg_active = 0;
        }
    }

    VkCommandPoolCreateInfo cpci;
    memset(&cpci, 0, sizeof(cpci));
    cpci.sType = VK_STRUCTURE_TYPE_COMMAND_POOL_CREATE_INFO;
    cpci.flags = VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT;
    cpci.queueFamilyIndex = g_gfx_queue_family;
    if (real_vkCreateCommandPool(device, &cpci, NULL, &sc->cmd_pool) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    VkCommandBufferAllocateInfo cbai;
    memset(&cbai, 0, sizeof(cbai));
    cbai.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_ALLOCATE_INFO;
    cbai.commandPool = sc->cmd_pool;
    cbai.level = VK_COMMAND_BUFFER_LEVEL_PRIMARY;
    cbai.commandBufferCount = CMD_RING_SIZE;
    if (real_vkAllocateCommandBuffers(device, &cbai, sc->cmd_ring) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    VkFenceCreateInfo fci;
    memset(&fci, 0, sizeof(fci));
    fci.sType = VK_STRUCTURE_TYPE_FENCE_CREATE_INFO;
    fci.flags = VK_FENCE_CREATE_SIGNALED_BIT;
    for (int i = 0; i < CMD_RING_SIZE; i++) {
        if (real_vkCreateFence(device, &fci, NULL, &sc->cmd_fences[i]) != VK_SUCCESS ||
            real_vkCreateSemaphore(device, &sem_ci, NULL, &sc->fg_acquire_sems[i]) != VK_SUCCESS) {
            destroy_swapchain_ctx_locked(sc);
            pthread_mutex_unlock(&g_lock);
            return res;
        }
    }

    VkDescriptorPoolSize pool_sz;
    pool_sz.type = VK_DESCRIPTOR_TYPE_COMBINED_IMAGE_SAMPLER;
    pool_sz.descriptorCount = CMD_RING_SIZE * 2;

    VkDescriptorPoolCreateInfo dpci;
    memset(&dpci, 0, sizeof(dpci));
    dpci.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_POOL_CREATE_INFO;
    dpci.maxSets = CMD_RING_SIZE;
    dpci.poolSizeCount = 1;
    dpci.pPoolSizes = &pool_sz;
    if (real_vkCreateDescriptorPool(device, &dpci, NULL, &sc->desc_pool) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    VkDescriptorSetLayout layouts[CMD_RING_SIZE];
    for (int i = 0; i < CMD_RING_SIZE; i++) layouts[i] = g_desc_layout;

    VkDescriptorSetAllocateInfo dsai;
    memset(&dsai, 0, sizeof(dsai));
    dsai.sType = VK_STRUCTURE_TYPE_DESCRIPTOR_SET_ALLOCATE_INFO;
    dsai.descriptorPool = sc->desc_pool;
    dsai.descriptorSetCount = CMD_RING_SIZE;
    dsai.pSetLayouts = layouts;
    if (real_vkAllocateDescriptorSets(device, &dsai, sc->desc_ring) != VK_SUCCESS) {
        destroy_swapchain_ctx_locked(sc);
        pthread_mutex_unlock(&g_lock);
        return res;
    }

    LOGI("Swapchain hooked: internal=%ux%u -> output=%ux%u (imgs=%u, FSR=%d, FrameGen=%d, RCAS=%.2f)",
         sc->game_w, sc->game_h, sc->out_w, sc->out_h,
         sc->image_count, g_fsr_mode, sc->fg_active, (double)g_rcas_sharpness);

    pthread_mutex_unlock(&g_lock);
    return res;
}

static void hook_vkDestroySwapchainKHR(
    VkDevice device,
    VkSwapchainKHR swapchain,
    const VkAllocationCallbacks *pAllocator
) {
    pthread_mutex_lock(&g_lock);
    SwapchainCtx *sc = find_swapchain_ctx(swapchain);
    if (sc) {
        destroy_swapchain_ctx_locked(sc);
    }
    pthread_mutex_unlock(&g_lock);
    real_vkDestroySwapchainKHR(device, swapchain, pAllocator);
}

static VkResult hook_vkGetSwapchainImagesKHR(
    VkDevice device,
    VkSwapchainKHR swapchain,
    uint32_t *pSwapchainImageCount,
    VkImage *pSwapchainImages
) {
    pthread_mutex_lock(&g_lock);
    SwapchainCtx *sc = find_swapchain_ctx(swapchain);
    if (sc && pSwapchainImageCount) {
        if (!pSwapchainImages) {
            *pSwapchainImageCount = sc->image_count;
            pthread_mutex_unlock(&g_lock);
            return VK_SUCCESS;
        }
        uint32_t to_copy = *pSwapchainImageCount;
        VkResult r = VK_SUCCESS;
        if (to_copy < sc->image_count) {
            r = VK_INCOMPLETE;
        } else {
            to_copy = sc->image_count;
        }
        for (uint32_t i = 0; i < to_copy; i++) {
            pSwapchainImages[i] = sc->virtual_images[i];
        }
        *pSwapchainImageCount = to_copy;
        pthread_mutex_unlock(&g_lock);
        return r;
    }
    pthread_mutex_unlock(&g_lock);
    return real_vkGetSwapchainImagesKHR(device, swapchain, pSwapchainImageCount, pSwapchainImages);
}

static VkResult hook_vkAcquireNextImageKHR(
    VkDevice device,
    VkSwapchainKHR swapchain,
    uint64_t timeout,
    VkSemaphore semaphore,
    VkFence fence,
    uint32_t *pImageIndex
) {
    SwapchainCtx *sc = find_swapchain_ctx(swapchain);
    if (!sc || !pImageIndex) {
        return real_vkAcquireNextImageKHR(device, swapchain, timeout, semaphore, fence, pImageIndex);
    }

    uint32_t real_idx = 0;
    VkResult res = real_vkAcquireNextImageKHR(device, swapchain, timeout, semaphore, fence, &real_idx);
    if (res != VK_SUCCESS && res != VK_SUBOPTIMAL_KHR) {
        return res;
    }

    sc->pending_real_idx = real_idx;
    if (sc->fg_active) {
        uint32_t v_idx = sc->virtual_cursor % sc->image_count;
        sc->virtual_cursor++;
        *pImageIndex = v_idx;
    } else {
        *pImageIndex = real_idx;
    }
    return res;
}

static void cmd_copy_virtual_to_history(VkCommandBuffer cmd, SwapchainCtx *sc, uint32_t v_idx, int first_init) {
    VkImageMemoryBarrier pre[2];
    memset(pre, 0, sizeof(pre));

    pre[0].sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER;
    pre[0].srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT | VK_ACCESS_SHADER_READ_BIT;
    pre[0].dstAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
    pre[0].oldLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    pre[0].newLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
    pre[0].srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    pre[0].dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    pre[0].image = sc->virtual_images[v_idx];
    pre[0].subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    pre[0].subresourceRange.levelCount = 1;
    pre[0].subresourceRange.layerCount = 1;

    pre[1].sType = VK_STRUCTURE_TYPE_IMAGE_MEMORY_BARRIER;
    pre[1].srcAccessMask = first_init ? 0 : VK_ACCESS_SHADER_READ_BIT;
    pre[1].dstAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
    pre[1].oldLayout = first_init ? VK_IMAGE_LAYOUT_UNDEFINED : VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;
    pre[1].newLayout = VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL;
    pre[1].srcQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    pre[1].dstQueueFamilyIndex = VK_QUEUE_FAMILY_IGNORED;
    pre[1].image = sc->history_img;
    pre[1].subresourceRange.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    pre[1].subresourceRange.levelCount = 1;
    pre[1].subresourceRange.layerCount = 1;

    real_vkCmdPipelineBarrier(
        cmd,
        VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT | VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
        VK_PIPELINE_STAGE_TRANSFER_BIT,
        0, 0, NULL, 0, NULL, 2, pre
    );

    VkImageCopy region;
    memset(&region, 0, sizeof(region));
    region.srcSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    region.srcSubresource.layerCount = 1;
    region.dstSubresource.aspectMask = VK_IMAGE_ASPECT_COLOR_BIT;
    region.dstSubresource.layerCount = 1;
    region.extent.width = sc->game_w;
    region.extent.height = sc->game_h;
    region.extent.depth = 1;

    real_vkCmdCopyImage(
        cmd,
        sc->virtual_images[v_idx], VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL,
        sc->history_img, VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL,
        1, &region
    );

    VkImageMemoryBarrier post[2];
    memset(post, 0, sizeof(post));
    post[0] = pre[0];
    post[0].srcAccessMask = VK_ACCESS_TRANSFER_READ_BIT;
    post[0].dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
    post[0].oldLayout = VK_IMAGE_LAYOUT_TRANSFER_SRC_OPTIMAL;
    post[0].newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;

    post[1] = pre[1];
    post[1].srcAccessMask = VK_ACCESS_TRANSFER_WRITE_BIT;
    post[1].dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
    post[1].oldLayout = VK_IMAGE_LAYOUT_TRANSFER_DST_OPTIMAL;
    post[1].newLayout = VK_IMAGE_LAYOUT_SHADER_READ_ONLY_OPTIMAL;

    real_vkCmdPipelineBarrier(
        cmd,
        VK_PIPELINE_STAGE_TRANSFER_BIT,
        VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
        0, 0, NULL, 0, NULL, 2, post
    );
}

static VkResult hook_vkQueuePresentKHR(VkQueue queue, const VkPresentInfoKHR *pPresentInfo) {
    if (!pPresentInfo || pPresentInfo->swapchainCount != 1 || !pPresentInfo->pSwapchains || !pPresentInfo->pImageIndices) {
        return real_vkQueuePresentKHR(queue, pPresentInfo);
    }

    SwapchainCtx *sc = find_swapchain_ctx(pPresentInfo->pSwapchains[0]);
    if (!sc) {
        return real_vkQueuePresentKHR(queue, pPresentInfo);
    }

    VkDevice dev = sc->device;
    uint32_t v_idx = pPresentInfo->pImageIndices[0];
    if (v_idx >= sc->image_count) v_idx = 0;
    sc->virtual_layout_init[v_idx] = 1;

    uint32_t real_idx_a = sc->pending_real_idx;
    if (real_idx_a >= sc->image_count) real_idx_a = 0;

    float easu_flag = (sc->fsr_active && (sc->out_w != sc->game_w || sc->out_h != sc->game_h)) ? 1.0f : 0.0f;

    VkPipelineStageFlags wait_stages[8];
    uint32_t wait_count = pPresentInfo->waitSemaphoreCount;
    if (wait_count > 8) wait_count = 8;
    for (uint32_t i = 0; i < wait_count; i++) {
        wait_stages[i] = VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT | VK_PIPELINE_STAGE_TRANSFER_BIT;
    }

    /* ---------------------------------------------------------------------- */
    /* Mode 1: AMD FSR 1.0 Only (or FrameGen warmup frame 0)                  */
    /* ---------------------------------------------------------------------- */
    if (!sc->fg_active || !sc->has_history) {
        uint32_t r = (sc->ring_cursor++) & (CMD_RING_SIZE - 1);
        real_vkWaitForFences(dev, 1, &sc->cmd_fences[r], VK_TRUE, 1000000000ULL);
        real_vkResetFences(dev, 1, &sc->cmd_fences[r]);

        update_desc_pair(dev, sc->desc_ring[r], sc->virtual_views[v_idx], sc->virtual_views[v_idx]);

        VkCommandBuffer cmd = sc->cmd_ring[r];
        real_vkResetCommandBuffer(cmd, 0);

        VkCommandBufferBeginInfo cbbi;
        memset(&cbbi, 0, sizeof(cbbi));
        cbbi.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
        cbbi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
        real_vkBeginCommandBuffer(cmd, &cbbi);

        if (sc->fg_active && !sc->has_history) {
            cmd_copy_virtual_to_history(cmd, sc, v_idx, 1);
            sc->has_history = 1;
            sc->last_present_ns = monotonic_ns();
        } else {
            VkMemoryBarrier mb;
            memset(&mb, 0, sizeof(mb));
            mb.sType = VK_STRUCTURE_TYPE_MEMORY_BARRIER;
            mb.srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
            mb.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
            real_vkCmdPipelineBarrier(
                cmd,
                VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT,
                VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
                0, 1, &mb, 0, NULL, 0, NULL
            );
        }

        record_fullscreen_pass(cmd, sc, real_idx_a, sc->pipe_fsr, sc->desc_ring[r], easu_flag);
        real_vkEndCommandBuffer(cmd);

        VkSemaphore done_sem = sc->present_sems[real_idx_a];
        VkSubmitInfo si;
        memset(&si, 0, sizeof(si));
        si.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
        si.waitSemaphoreCount = wait_count;
        si.pWaitSemaphores = pPresentInfo->pWaitSemaphores;
        si.pWaitDstStageMask = wait_stages;
        si.commandBufferCount = 1;
        si.pCommandBuffers = &cmd;
        si.signalSemaphoreCount = 1;
        si.pSignalSemaphores = &done_sem;

        if (real_vkQueueSubmit(queue, 1, &si, sc->cmd_fences[r]) != VK_SUCCESS) {
            return real_vkQueuePresentKHR(queue, pPresentInfo);
        }

        VkPresentInfoKHR pi = *pPresentInfo;
        pi.waitSemaphoreCount = 1;
        pi.pWaitSemaphores = &done_sem;
        pi.pImageIndices = &real_idx_a;
        sc->present_counter++;
        return real_vkQueuePresentKHR(queue, &pi);
    }

    /* ---------------------------------------------------------------------- */
    /* Mode 2: Vulkan 2x Motion-Compensated Frame Generation + FSR 1.0        */
    /* ---------------------------------------------------------------------- */
    int64_t now_ns = monotonic_ns();
    int64_t delta_ns = now_ns - sc->last_present_ns;
    sc->last_present_ns = now_ns;
    if (delta_ns >= 6000000LL && delta_ns <= 60000000LL) {
        sc->smoothed_frame_ns = (sc->smoothed_frame_ns * 3LL + delta_ns) / 4LL;
    }

    /* Pass A (t = 0): Synthesize motion-compensated midpoint frame (N-1 -> N) */
    uint32_t r_a = (sc->ring_cursor++) & (CMD_RING_SIZE - 1);
    real_vkWaitForFences(dev, 1, &sc->cmd_fences[r_a], VK_TRUE, 1000000000ULL);
    real_vkResetFences(dev, 1, &sc->cmd_fences[r_a]);

    update_desc_pair(dev, sc->desc_ring[r_a], sc->virtual_views[v_idx], sc->history_view);

    VkCommandBuffer cmd_a = sc->cmd_ring[r_a];
    real_vkResetCommandBuffer(cmd_a, 0);

    VkCommandBufferBeginInfo cbbi;
    memset(&cbbi, 0, sizeof(cbbi));
    cbbi.sType = VK_STRUCTURE_TYPE_COMMAND_BUFFER_BEGIN_INFO;
    cbbi.flags = VK_COMMAND_BUFFER_USAGE_ONE_TIME_SUBMIT_BIT;
    real_vkBeginCommandBuffer(cmd_a, &cbbi);

    VkMemoryBarrier mb;
    memset(&mb, 0, sizeof(mb));
    mb.sType = VK_STRUCTURE_TYPE_MEMORY_BARRIER;
    mb.srcAccessMask = VK_ACCESS_COLOR_ATTACHMENT_WRITE_BIT;
    mb.dstAccessMask = VK_ACCESS_SHADER_READ_BIT;
    real_vkCmdPipelineBarrier(
        cmd_a,
        VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT,
        VK_PIPELINE_STAGE_FRAGMENT_SHADER_BIT,
        0, 1, &mb, 0, NULL, 0, NULL
    );

    record_fullscreen_pass(cmd_a, sc, real_idx_a, sc->pipe_fg, sc->desc_ring[r_a], easu_flag);
    real_vkEndCommandBuffer(cmd_a);

    VkSemaphore sem_a = sc->present_sems[real_idx_a];
    VkSubmitInfo si_a;
    memset(&si_a, 0, sizeof(si_a));
    si_a.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    si_a.waitSemaphoreCount = wait_count;
    si_a.pWaitSemaphores = pPresentInfo->pWaitSemaphores;
    si_a.pWaitDstStageMask = wait_stages;
    si_a.commandBufferCount = 1;
    si_a.pCommandBuffers = &cmd_a;
    si_a.signalSemaphoreCount = 1;
    si_a.pSignalSemaphores = &sem_a;

    if (real_vkQueueSubmit(queue, 1, &si_a, sc->cmd_fences[r_a]) != VK_SUCCESS) {
        sc->has_history = 0;
        return VK_ERROR_DEVICE_LOST;
    }

    VkPresentInfoKHR pi_a = *pPresentInfo;
    pi_a.waitSemaphoreCount = 1;
    pi_a.pWaitSemaphores = &sem_a;
    pi_a.pImageIndices = &real_idx_a;
    VkResult res_a = real_vkQueuePresentKHR(queue, &pi_a);
    if (res_a < 0) {
        sc->has_history = 0;
        return res_a;
    }

    /* Even 50% temporal midpoint pacing for 2x VSync cadence */
    int64_t elapsed_ns = monotonic_ns() - now_ns;
    int64_t pace_ns = (sc->smoothed_frame_ns * 44LL) / 100LL - elapsed_ns;
    if (pace_ns > 14000000LL) pace_ns = 14000000LL;
    if (pace_ns >= 2500000LL) {
        sleep_ns(pace_ns);
    }

    /* Pass B (t = +0.5T): Acquire second swapchain buffer, update history, FSR upscale real frame N */
    uint32_t r_b = (sc->ring_cursor++) & (CMD_RING_SIZE - 1);
    real_vkWaitForFences(dev, 1, &sc->cmd_fences[r_b], VK_TRUE, 1000000000ULL);

    uint32_t real_idx_b = 0;
    VkResult res_acq = real_vkAcquireNextImageKHR(
        dev, sc->swapchain, 250000000ULL /* 250ms */,
        sc->fg_acquire_sems[r_b], NULL, &real_idx_b
    );
    if ((res_acq != VK_SUCCESS && res_acq != VK_SUBOPTIMAL_KHR) || real_idx_b >= sc->image_count) {
        sc->has_history = 0;
        return (res_acq == VK_ERROR_OUT_OF_DATE_KHR) ? res_acq : res_a;
    }

    real_vkResetFences(dev, 1, &sc->cmd_fences[r_b]);
    update_desc_pair(dev, sc->desc_ring[r_b], sc->virtual_views[v_idx], sc->virtual_views[v_idx]);

    VkCommandBuffer cmd_b = sc->cmd_ring[r_b];
    real_vkResetCommandBuffer(cmd_b, 0);
    real_vkBeginCommandBuffer(cmd_b, &cbbi);

    cmd_copy_virtual_to_history(cmd_b, sc, v_idx, 0);
    record_fullscreen_pass(cmd_b, sc, real_idx_b, sc->pipe_fsr, sc->desc_ring[r_b], easu_flag);
    real_vkEndCommandBuffer(cmd_b);

    VkPipelineStageFlags acq_stage = VK_PIPELINE_STAGE_COLOR_ATTACHMENT_OUTPUT_BIT;
    VkSemaphore sem_b = sc->present_sems[real_idx_b];

    VkSubmitInfo si_b;
    memset(&si_b, 0, sizeof(si_b));
    si_b.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
    si_b.waitSemaphoreCount = 1;
    si_b.pWaitSemaphores = &sc->fg_acquire_sems[r_b];
    si_b.pWaitDstStageMask = &acq_stage;
    si_b.commandBufferCount = 1;
    si_b.pCommandBuffers = &cmd_b;
    si_b.signalSemaphoreCount = 1;
    si_b.pSignalSemaphores = &sem_b;

    if (real_vkQueueSubmit(queue, 1, &si_b, sc->cmd_fences[r_b]) != VK_SUCCESS) {
        sc->has_history = 0;
        return res_a;
    }

    VkPresentInfoKHR pi_b = *pPresentInfo;
    pi_b.waitSemaphoreCount = 1;
    pi_b.pWaitSemaphores = &sem_b;
    pi_b.pImageIndices = &real_idx_b;
    sc->present_counter += 2;
    return real_vkQueuePresentKHR(queue, &pi_b);
}

static PFN_vkVoidFunction hook_vkGetDeviceProcAddr(VkDevice device, const char *pName) {
    PFN_vkVoidFunction hooked = lookup_hook_proc(pName);
    if (hooked) return hooked;
    return real_vkGetDeviceProcAddr ? real_vkGetDeviceProcAddr(device, pName) : NULL;
}

static PFN_vkVoidFunction hook_vkGetInstanceProcAddr(VkInstance instance, const char *pName) {
    PFN_vkVoidFunction hooked = lookup_hook_proc(pName);
    if (hooked) return hooked;
    return real_vkGetInstanceProcAddr ? real_vkGetInstanceProcAddr(instance, pName) : NULL;
}

static PFN_vkVoidFunction lookup_hook_proc(const char *name) {
    if (!name) return NULL;
    if (strcmp(name, "vkCreateInstance") == 0) return (PFN_vkVoidFunction)hook_vkCreateInstance;
    if (strcmp(name, "vkCreateDevice") == 0) return (PFN_vkVoidFunction)hook_vkCreateDevice;
    if (strcmp(name, "vkDestroyDevice") == 0) return (PFN_vkVoidFunction)hook_vkDestroyDevice;
    if (strcmp(name, "vkGetInstanceProcAddr") == 0) return (PFN_vkVoidFunction)hook_vkGetInstanceProcAddr;
    if (strcmp(name, "vkGetDeviceProcAddr") == 0) return (PFN_vkVoidFunction)hook_vkGetDeviceProcAddr;
    if (strcmp(name, "vkCreateRenderPass") == 0) return (PFN_vkVoidFunction)hook_vkCreateRenderPass;
    if (strcmp(name, "vkCmdPipelineBarrier") == 0) return (PFN_vkVoidFunction)hook_vkCmdPipelineBarrier;
    if (strcmp(name, "vkCreateSwapchainKHR") == 0) return (PFN_vkVoidFunction)hook_vkCreateSwapchainKHR;
    if (strcmp(name, "vkDestroySwapchainKHR") == 0) return (PFN_vkVoidFunction)hook_vkDestroySwapchainKHR;
    if (strcmp(name, "vkGetSwapchainImagesKHR") == 0) return (PFN_vkVoidFunction)hook_vkGetSwapchainImagesKHR;
    if (strcmp(name, "vkAcquireNextImageKHR") == 0) return (PFN_vkVoidFunction)hook_vkAcquireNextImageKHR;
    if (strcmp(name, "vkQueuePresentKHR") == 0) return (PFN_vkVoidFunction)hook_vkQueuePresentKHR;
    return NULL;
}

/* -------------------------------------------------------------------------- */
/* Self-verifying ARM64 .bss dispatch table hooker for libfzvulkan.so         */
/* -------------------------------------------------------------------------- */

static void **decode_fzvulkan_bss_slot(void *stub_addr) {
    if (!stub_addr) return NULL;
    const uint32_t *ins = (const uint32_t *)stub_addr;
    uint32_t i0 = ins[0];
    uint32_t i1 = ins[1];

    /* Expect: adrp x16, #page ; ldr x16, [x16, #uimm12*8] */
    if ((i0 & 0x9F00001FU) != 0x90000010U) return NULL;
    if ((i1 & 0xFFC003FFU) != 0xF9400210U) return NULL;

    int64_t imm21 = (int64_t)((((i0 >> 5) & 0x7FFFFU) << 2) | ((i0 >> 29) & 0x3U));
    if (imm21 & (1LL << 20)) {
        imm21 -= (1LL << 21);
    }
    uintptr_t page = ((uintptr_t)stub_addr & ~0xFFFULL) + (uintptr_t)(imm21 << 12);
    uintptr_t off = (uintptr_t)(((i1 >> 10) & 0xFFFU) << 3);
    return (void **)(page + off);
}

static int hook_fz_slot(void *fz_handle, const char *name, void *hook_fn, void **out_orig, int require_orig) {
    void *sym = dlsym(fz_handle, name);
    void **slot = decode_fzvulkan_bss_slot(sym);
    if (!slot || (require_orig && !*slot)) {
        LOGW("Could not locate initialized .bss slot for %s (sym=%p, slot=%p)", name, sym, (void *)slot);
        return -1;
    }
    if (out_orig && !*out_orig && *slot) {
        *out_orig = *slot;
    }
    __atomic_store_n(slot, hook_fn, __ATOMIC_SEQ_CST);
    return 0;
}

static int g_allocator_verified = 0;

static void verify_and_fix_fzvulkan_allocator_got(void *gtav, void *fz, PFN_vkGetInstanceProcAddr fz_gipa) {
    if (g_allocator_verified || !gtav || !fz || !fz_gipa) return;

    void *gtav_new  = dlsym(gtav, "_Znwm");
    void *gtav_del  = dlsym(gtav, "_ZdlPv");
    void *gtav_newa = dlsym(gtav, "_Znam");
    void *gtav_dela = dlsym(gtav, "_ZdaPv");
    if (!gtav_new || !gtav_del || !gtav_newa || !gtav_dela) {
        return;
    }

    uintptr_t gipa_va = (uintptr_t)fz_gipa & 0x00FFFFFFFFFFFFFFULL;
    if (gipa_va <= 0x25370ULL) return;
    uintptr_t fz_base = gipa_va - 0x25370ULL;
    if ((fz_base & 0xFFFULL) != 0) return;
    if (*(const uint32_t *)fz_base != 0x464C457FU) return;

    void *fz_weak_del = dlsym(fz, "_ZdlPv");
    if (((uintptr_t)fz_weak_del & 0x00FFFFFFFFFFFFFFULL) != (fz_base + 0x4B104ULL)) {
        return;
    }

    void **slot_new  = (void **)(fz_base + 0x59F78ULL);
    void **slot_del  = (void **)(fz_base + 0x5A0F8ULL);
    void **slot_newa = (void **)(fz_base + 0x5A378ULL);
    void **slot_dela = (void **)(fz_base + 0x5A380ULL);

    if (*slot_new == gtav_new && *slot_del == gtav_del &&
        *slot_newa == gtav_newa && *slot_dela == gtav_dela) {
        g_allocator_verified = 1;
        LOGI("Verified RAGE C++ allocator GOT binding (_Znwm=%p, _ZdlPv=%p)", gtav_new, gtav_del);
        return;
    }

    long sc_ps = sysconf(_SC_PAGESIZE);
    uintptr_t psize = (sc_ps > 0) ? (uintptr_t)sc_ps : 4096ULL;
    uintptr_t pstart = (fz_base + 0x59F78ULL) & ~(psize - 1ULL);
    uintptr_t pend = ((fz_base + 0x5A388ULL) + psize - 1ULL) & ~(psize - 1ULL);

    if (mprotect((void *)pstart, (size_t)(pend - pstart), PROT_READ | PROT_WRITE) == 0) {
        __atomic_store_n(slot_new,  gtav_new,  __ATOMIC_SEQ_CST);
        __atomic_store_n(slot_del,  gtav_del,  __ATOMIC_SEQ_CST);
        __atomic_store_n(slot_newa, gtav_newa, __ATOMIC_SEQ_CST);
        __atomic_store_n(slot_dela, gtav_dela, __ATOMIC_SEQ_CST);
        (void)mprotect((void *)pstart, (size_t)(pend - pstart), PROT_READ);
        g_allocator_verified = 1;
        LOGI("Repaired libfzvulkan C++ allocator GOT -> RAGE (_Znwm=%p, _ZdlPv=%p)", gtav_new, gtav_del);
    } else {
        LOGW("Failed to mprotect libfzvulkan GOT at %p", (void *)pstart);
    }
}

static void install_fzvulkan_hooks_locked(void) {
    /*
     * CRITICAL: Never dlopen("libfzvulkan.so") before libgtav.so is loaded!
     * Both libraries use DF_BIND_NOW, and libfzvulkan.so exports weak C++
     * operator new/delete (_Znwm / _ZdlPv -> je_free) while libgtav.so exports
     * strong overrides (RAGE sysMemAllocator) and calls libfzvulkan.so's libc++
     * std::__ndk1::basic_string::append. Using RTLD_NOLOAD guarantees we only
     * inspect libfzvulkan.so AFTER System.loadLibrary("gtav") has loaded both
     * in a single load group with libgtav.so at the root.
     */
    void *gtav = dlopen("libgtav.so", RTLD_NOW | RTLD_NOLOAD);
    void *fz = dlopen("libfzvulkan.so", RTLD_NOW | RTLD_NOLOAD);
    if (!gtav || !fz) {
        LOGW("Deferred Vulkan hook install until libgtav.so + libfzvulkan.so are loaded (gtav=%p, fz=%p)", gtav, fz);
        return;
    }

    PFN_vkGetInstanceProcAddr fz_gipa = (PFN_vkGetInstanceProcAddr)dlsym(fz, "vkGetInstanceProcAddr");
    if (!fz_gipa) {
        LOGW("vkGetInstanceProcAddr missing in libfzvulkan.so");
        return;
    }

    verify_and_fix_fzvulkan_allocator_got(gtav, fz, fz_gipa);

    if (g_hooks_installed) return;
    if (g_fsr_mode <= 0 && g_fg_mode <= 0) return;

    /* Trigger libfzvulkan's pthread_once driver loader (GTAV_VULKAN_DRIVER + RAGE sm_Master are ready!) */
    (void)fz_gipa(NULL, "vkEnumerateInstanceVersion");

    void *orig_gipa = NULL;
    if (hook_fz_slot(fz, "vkGetInstanceProcAddr", (void *)hook_vkGetInstanceProcAddr, &orig_gipa, 1) != 0) {
        return;
    }
    real_vkGetInstanceProcAddr = (PFN_vkGetInstanceProcAddr)orig_gipa;
    real_vkCreateInstance = (PFN_vkCreateInstance)real_vkGetInstanceProcAddr(NULL, "vkCreateInstance");

    hook_fz_slot(fz, "vkCreateInstance", (void *)hook_vkCreateInstance, (void **)&real_vkCreateInstance, 0);
    hook_fz_slot(fz, "vkCreateDevice", (void *)hook_vkCreateDevice, (void **)&real_vkCreateDevice, 0);
    hook_fz_slot(fz, "vkDestroyDevice", (void *)hook_vkDestroyDevice, (void **)&real_vkDestroyDevice, 0);
    hook_fz_slot(fz, "vkGetDeviceProcAddr", (void *)hook_vkGetDeviceProcAddr, (void **)&real_vkGetDeviceProcAddr, 0);
    hook_fz_slot(fz, "vkCreateRenderPass", (void *)hook_vkCreateRenderPass, (void **)&real_vkCreateRenderPass, 0);
    hook_fz_slot(fz, "vkCmdPipelineBarrier", (void *)hook_vkCmdPipelineBarrier, (void **)&real_vkCmdPipelineBarrier, 0);
    hook_fz_slot(fz, "vkCreateSwapchainKHR", (void *)hook_vkCreateSwapchainKHR, (void **)&real_vkCreateSwapchainKHR, 0);
    hook_fz_slot(fz, "vkDestroySwapchainKHR", (void *)hook_vkDestroySwapchainKHR, (void **)&real_vkDestroySwapchainKHR, 0);
    hook_fz_slot(fz, "vkGetSwapchainImagesKHR", (void *)hook_vkGetSwapchainImagesKHR, (void **)&real_vkGetSwapchainImagesKHR, 0);
    hook_fz_slot(fz, "vkAcquireNextImageKHR", (void *)hook_vkAcquireNextImageKHR, (void **)&real_vkAcquireNextImageKHR, 0);
    hook_fz_slot(fz, "vkQueuePresentKHR", (void *)hook_vkQueuePresentKHR, (void **)&real_vkQueuePresentKHR, 0);

    g_hooks_installed = 1;
    LOGI("Installed libfzvulkan .bss hooks for AMD FSR 1.0 + Vulkan Frame Generation");
}

/* -------------------------------------------------------------------------- */
/* JNI Entrypoints (com.thegwchr.fuzzy.S23UltraOptimizer)                     */
/* -------------------------------------------------------------------------- */

JNIEXPORT jboolean JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeEarlyInit(
    JNIEnv *env, jclass clazz, jstring filesDirStr, jstring cacheDirStr
) {
    (void)clazz;
    pthread_mutex_lock(&g_lock);
    g_is_s23_ultra_soc = detect_sm8550_soc();

    const char *files_dir = filesDirStr ? (*env)->GetStringUTFChars(env, filesDirStr, NULL) : NULL;
    const char *cache_dir = cacheDirStr ? (*env)->GetStringUTFChars(env, cacheDirStr, NULL) : NULL;

    const char *base = files_dir ? files_dir : cache_dir;
    if (base && base[0]) {
        char vk_cache[512];
        size_t blen = strlen(base);
        const char *sub = "/shader-cache";
        size_t slen = strlen(sub);
        if (blen + slen + 1 < sizeof(vk_cache)) {
            memcpy(vk_cache, base, blen);
            memcpy(vk_cache + blen, sub, slen + 1);
            mkdir(vk_cache, 0770);
            setenv("GTAV_VULKAN_CACHE_PATH", vk_cache, 1);
        }
    }

    if (files_dir) (*env)->ReleaseStringUTFChars(env, filesDirStr, files_dir);
    if (cache_dir) (*env)->ReleaseStringUTFChars(env, cacheDirStr, cache_dir);

    pthread_mutex_unlock(&g_lock);
    return g_is_s23_ultra_soc ? JNI_TRUE : JNI_FALSE;
}

JNIEXPORT void JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeSetAdrenoTurbo(
    JNIEnv *env, jclass clazz, jboolean enable
) {
    (void)env;
    (void)clazz;

    /* Prefer libfzvulkan's built-in adrenotools_set_turbo(bool) if already loaded */
    void *fz = dlopen("libfzvulkan.so", RTLD_NOW | RTLD_NOLOAD);
    if (fz) {
        pfn_adrenotools_set_turbo fn = (pfn_adrenotools_set_turbo)dlsym(fz, "adrenotools_set_turbo");
        if (fn) {
            fn(enable ? true : false);
            LOGI("Adreno 740 turbo via adrenotools_set_turbo(%d)", enable ? 1 : 0);
            return;
        }
    }

    int fd = open("/dev/kgsl-3d0", O_RDWR | O_CLOEXEC);
    if (fd >= 0) {
        /* KGSL_PROP_PWRCTRL: 0 = disable GPU nap/slumber (turbo), 1 = default power mgmt */
        unsigned int pwrctrl = enable ? 0U : 1U;
        struct kgsl_device_getproperty prop;
        prop.type = KGSL_PROP_PWRCTRL;
        prop.value = &pwrctrl;
        prop.sizebytes = sizeof(pwrctrl);
        (void)ioctl(fd, IOCTL_KGSL_DEVICE_SETPROPERTY, &prop);
        close(fd);
    }
}

JNIEXPORT void JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeConfigureFsrAndFrameGen(
    JNIEnv *env, jclass clazz,
    jint fsrMode, jfloat rcasSharpness, jint frameGenMode,
    jint targetOutW, jint targetOutH
) {
    (void)env;
    (void)clazz;

    pthread_mutex_lock(&g_lock);
    g_fsr_mode = (fsrMode >= 0 && fsrMode <= 4) ? (int)fsrMode : 0;
    if (rcasSharpness < 0.0f) rcasSharpness = 0.0f;
    if (rcasSharpness > 1.0f) rcasSharpness = 1.0f;
    g_rcas_sharpness = (float)rcasSharpness;
    g_fg_mode = (frameGenMode > 0) ? 1 : 0;
    g_target_out_w = (targetOutW > 0) ? ((uint32_t)targetOutW & ~1u) : 0;
    g_target_out_h = (targetOutH > 0) ? ((uint32_t)targetOutH & ~1u) : 0;

    /*
     * Store configuration only; NEVER load or hook libfzvulkan.so here because
     * nativeConfigureFsrAndFrameGen runs before System.loadLibrary("gtav")!
     * If libgtav.so is already loaded in this process, refresh hooks safely.
     */
    if (dlopen("libgtav.so", RTLD_NOW | RTLD_NOLOAD) != NULL) {
        install_fzvulkan_hooks_locked();
    }
    LOGI("Configured FSR=%d (RCAS=%.2f), FrameGen=%d, targetOut=%ux%u",
         g_fsr_mode, (double)g_rcas_sharpness, g_fg_mode, g_target_out_w, g_target_out_h);
    pthread_mutex_unlock(&g_lock);
}

JNIEXPORT void JNICALL
Java_com_thegwchr_fuzzy_S23UltraOptimizer_nativeInstallVulkanHooks(
    JNIEnv *env, jclass clazz
) {
    (void)env;
    (void)clazz;

    pthread_mutex_lock(&g_lock);
    install_fzvulkan_hooks_locked();
    pthread_mutex_unlock(&g_lock);
}
