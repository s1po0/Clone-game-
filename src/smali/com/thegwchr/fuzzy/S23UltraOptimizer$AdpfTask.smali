.class final Lcom/thegwchr/fuzzy/S23UltraOptimizer$AdpfTask;
.super Ljava/lang/Object;
.source "S23UltraOptimizer.java"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field private final activity:Landroid/app/Activity;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/thegwchr/fuzzy/S23UltraOptimizer$AdpfTask;->activity:Landroid/app/Activity;

    return-void
.end method


# virtual methods
.method public run()V
    .locals 0

    iget-object p0, p0, Lcom/thegwchr/fuzzy/S23UltraOptimizer$AdpfTask;->activity:Landroid/app/Activity;

    invoke-static {p0}, Lcom/thegwchr/fuzzy/S23UltraOptimizer;->initAdpfSession(Landroid/content/Context;)V

    return-void
.end method
