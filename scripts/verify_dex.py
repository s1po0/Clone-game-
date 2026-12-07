#!/usr/bin/env python3
"""
Dalvik/ART Bytecode Verifier for APK DEX files (via dexlib2 + JPype).
Catches VerifyError register-type conflicts, wide-pair clobbers, return-type mismatches,
move-result mismatches, and unresolved intra-APK method/field references at build time.
"""

import sys
import zipfile
from pathlib import Path
import jdk4py
import jpype
import jpype.imports

APKTOOL_JAR = Path("/tmp/tools/signers/postar-apktool-node-0.3.4.tgz/package/lib/apktool.jar")


def ensure_jvm():
    if not jpype.isJVMStarted():
        jvm_lib = next(Path(jdk4py.JAVA_HOME).rglob("libjvm.so"))
        jpype.startJVM(str(jvm_lib), classpath=[str(APKTOOL_JAR)])


def verify_apk_dex(apk_path: Path) -> int:
    ensure_jvm()
    from com.android.tools.smali.dexlib2 import Opcodes
    from com.android.tools.smali.dexlib2.dexbacked import DexBackedDexFile
    from java.lang import Class

    dex_files = []
    with zipfile.ZipFile(apk_path, "r") as zf:
        for name in sorted(zf.namelist()):
            if name.startswith("classes") and name.endswith(".dex"):
                data = zf.read(name)
                dex_files.append((name, DexBackedDexFile(Opcodes.forApi(34), data)))

    defined_classes = set()
    class_dex_origin = {}
    duplicate_classes = []
    defined_methods = {}
    defined_fields = {}
    super_map = {}
    iface_map = {}

    for dex_name, dex in dex_files:
        for cls in dex.getClasses():
            ctype = str(cls.getType())
            if ctype in class_dex_origin:
                duplicate_classes.append((ctype, class_dex_origin[ctype], dex_name))
                continue
            class_dex_origin[ctype] = dex_name
            defined_classes.add(ctype)
            sup = cls.getSuperclass()
            if sup:
                super_map[ctype] = str(sup)
            iface_map[ctype] = [str(x) for x in cls.getInterfaces()]
            ms = defined_methods.setdefault(ctype, set())
            for m in cls.getMethods():
                params = "".join(str(p) for p in m.getParameterTypes())
                ms.add((str(m.getName()), f"({params}){m.getReturnType()}"))
            fs = defined_fields.setdefault(ctype, set())
            for f in cls.getStaticFields():
                fs.add((str(f.getName()), str(f.getType())))
            for f in cls.getInstanceFields():
                fs.add((str(f.getName()), str(f.getType())))

    def resolve_apk_method(cls_desc, name, proto):
        visited = set()
        stack = [cls_desc]
        while stack:
            c = stack.pop()
            if c in visited:
                continue
            visited.add(c)
            if c not in defined_classes:
                return True
            if (name, proto) in defined_methods.get(c, ()):
                return True
            if c in super_map:
                stack.append(super_map[c])
            stack.extend(iface_map.get(c, ()))
        return False

    def resolve_apk_field(cls_desc, name, ftype):
        visited = set()
        stack = [cls_desc]
        while stack:
            c = stack.pop()
            if c in visited:
                continue
            visited.add(c)
            if c not in defined_classes:
                return True
            if (name, ftype) in defined_fields.get(c, ()):
                return True
            if c in super_map:
                stack.append(super_map[c])
            stack.extend(iface_map.get(c, ()))
        return False

    TwoReg = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.TwoRegisterInstruction")
    ThreeReg = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.ThreeRegisterInstruction")
    RegRange = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.RegisterRangeInstruction")
    RefIns = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.ReferenceInstruction")
    SwitchIns = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.SwitchPayload")
    NarrowLitIns = Class.forName("com.android.tools.smali.dexlib2.iface.instruction.NarrowLiteralInstruction")
    MethodRef = Class.forName("com.android.tools.smali.dexlib2.iface.reference.MethodReference")
    FieldRef = Class.forName("com.android.tools.smali.dexlib2.iface.reference.FieldReference")

    def type_cat(desc):
        if desc in ("J", "D"):
            return "WIDE"
        if desc.startswith("L") or desc.startswith("["):
            return "OBJ"
        if desc == "V":
            return "VOID"
        return "INT"

    def merge_reg(t1, t2):
        if t1 == t2:
            return t1
        if t1 == "UNINIT":
            return t2
        if t2 == "UNINIT":
            return t1
        if (t1 == "ZERO" and t2 == "INT") or (t1 == "INT" and t2 == "ZERO"):
            return "INT"
        if (t1 == "ZERO" and t2 == "OBJ") or (t1 == "OBJ" and t2 == "ZERO"):
            return "OBJ"
        return "CONFLICT"

    def is_int_ok(t):
        return t in ("INT", "ZERO")

    def is_obj_ok(t):
        return t in ("OBJ", "ZERO")

    def can_throw(op):
        return op.startswith((
            "INVOKE_", "NEW_", "FILLED_NEW_ARRAY", "CHECK_CAST", "INSTANCE_OF",
            "ARRAY_LENGTH", "THROW", "MONITOR_", "AGET", "APUT", "IGET", "IPUT",
            "SGET", "SPUT", "DIV_INT", "REM_INT", "DIV_LONG", "REM_LONG"
        ))

    def verify_method(method):
        impl = method.getImplementation()
        if impl is None:
            return []
        reg_count = impl.getRegisterCount()
        is_static = (method.getAccessFlags() & 0x8) != 0
        params = [str(p) for p in method.getParameterTypes()]
        ret_type = str(method.getReturnType())

        arg_slots = []
        if not is_static:
            arg_slots.append("OBJ")
        for p in params:
            cat = type_cat(p)
            if cat == "WIDE":
                arg_slots.extend(["WIDE_LO", "WIDE_HI"])
            else:
                arg_slots.append(cat)

        if len(arg_slots) > reg_count:
            return [f"arg_slots ({len(arg_slots)}) > registerCount ({reg_count})"]

        init_state = ["UNINIT"] * (reg_count - len(arg_slots)) + arg_slots
        insns = list(impl.getInstructions())
        offsets = []
        off_to_idx = {}
        cur_off = 0
        for idx, ins in enumerate(insns):
            offsets.append(cur_off)
            off_to_idx[cur_off] = idx
            cur_off += ins.getCodeUnits()

        errors = []
        for idx, ins in enumerate(insns):
            if RefIns.isInstance(ins):
                ref = ins.getReference()
                if MethodRef.isInstance(ref):
                    dc = str(ref.getDefiningClass())
                    nm = str(ref.getName())
                    pr = "(" + "".join(str(p) for p in ref.getParameterTypes()) + ")" + str(ref.getReturnType())
                    if dc in defined_classes and not resolve_apk_method(dc, nm, pr):
                        errors.append(f"@{offsets[idx]} unresolved APK method {dc}->{nm}{pr}")
                elif FieldRef.isInstance(ref):
                    dc = str(ref.getDefiningClass())
                    nm = str(ref.getName())
                    ft = str(ref.getType())
                    if dc in defined_classes and not resolve_apk_field(dc, nm, ft):
                        errors.append(f"@{offsets[idx]} unresolved APK field {dc}->{nm}:{ft}")

        in_states = [None] * len(insns)
        in_states[0] = tuple(init_state)
        worklist = [0]

        handlers_for_idx = {}
        for tb in impl.getTryBlocks():
            start = tb.getStartCodeAddress()
            end = start + tb.getCodeUnitCount()
            hs = [eh.getHandlerCodeAddress() for eh in tb.getExceptionHandlers()]
            for idx, off in enumerate(offsets):
                if start <= off < end:
                    handlers_for_idx.setdefault(idx, []).extend(hs)

        while worklist:
            idx = worklist.pop()
            state = list(in_states[idx])
            ins = insns[idx]
            op = str(ins.getOpcode().name())
            off = offsets[idx]

            if can_throw(op):
                for h_off in handlers_for_idx.get(idx, []):
                    if h_off in off_to_idx:
                        h_idx = off_to_idx[h_off]
                        merged = tuple(state) if in_states[h_idx] is None else tuple(
                            merge_reg(a, b) for a, b in zip(in_states[h_idx], state)
                        )
                        if merged != in_states[h_idx]:
                            in_states[h_idx] = merged
                            worklist.append(h_idx)

            def check_reg(r, expected):
                if r < 0 or r >= reg_count:
                    errors.append(f"@{off} {op}: reg v{r} OOB (max {reg_count})")
                    return
                actual = state[r]
                if expected == "INT" and not is_int_ok(actual):
                    errors.append(f"@{off} {op}: expected INT in v{r}, got {actual}")
                elif expected == "OBJ" and not is_obj_ok(actual):
                    errors.append(f"@{off} {op}: expected OBJ in v{r}, got {actual}")
                elif expected == "WIDE":
                    if r + 1 >= reg_count or state[r] != "WIDE_LO" or state[r + 1] != "WIDE_HI":
                        errors.append(f"@{off} {op}: expected WIDE in v{r}:v{r+1}, got {state[r]}")

            def set_reg(r, cat):
                if r < 0 or r >= reg_count:
                    errors.append(f"@{off} {op}: write reg v{r} OOB")
                    return
                if r > 0 and state[r - 1] == "WIDE_LO":
                    state[r - 1] = "CONFLICT"
                if state[r] == "WIDE_LO" and r + 1 < reg_count:
                    state[r + 1] = "CONFLICT"
                if cat == "WIDE":
                    if r + 1 >= reg_count:
                        errors.append(f"@{off} {op}: wide write v{r} OOB")
                        return
                    if state[r + 1] == "WIDE_LO" and r + 2 < reg_count:
                        state[r + 2] = "CONFLICT"
                    state[r] = "WIDE_LO"
                    state[r + 1] = "WIDE_HI"
                else:
                    state[r] = cat

            fallthrough = True
            targets = []

            if op == "NOP" or op.endswith("_PAYLOAD") or op == "FILL_ARRAY_DATA":
                if op == "FILL_ARRAY_DATA":
                    check_reg(ins.getRegisterA(), "OBJ")
                elif op.endswith("_PAYLOAD"):
                    fallthrough = False
            elif op in ("MOVE", "MOVE_FROM16", "MOVE_16"):
                check_reg(ins.getRegisterB(), "INT")
                set_reg(ins.getRegisterA(), state[ins.getRegisterB()])
            elif op in ("MOVE_WIDE", "MOVE_WIDE_FROM16", "MOVE_WIDE_16"):
                check_reg(ins.getRegisterB(), "WIDE")
                set_reg(ins.getRegisterA(), "WIDE")
            elif op in ("MOVE_OBJECT", "MOVE_OBJECT_FROM16", "MOVE_OBJECT_16"):
                check_reg(ins.getRegisterB(), "OBJ")
                set_reg(ins.getRegisterA(), state[ins.getRegisterB()])
            elif op == "MOVE_RESULT":
                if idx == 0 or not str(insns[idx - 1].getOpcode().name()).startswith(("INVOKE_", "FILLED_NEW_ARRAY")):
                    errors.append(f"@{off} {op} not preceded by invoke")
                else:
                    prev_ref = insns[idx - 1].getReference()
                    if MethodRef.isInstance(prev_ref) and type_cat(str(prev_ref.getReturnType())) != "INT":
                        errors.append(f"@{off} {op} after {prev_ref.getReturnType()}")
                set_reg(ins.getRegisterA(), "INT")
            elif op == "MOVE_RESULT_WIDE":
                if idx > 0 and RefIns.isInstance(insns[idx - 1]):
                    prev_ref = insns[idx - 1].getReference()
                    if MethodRef.isInstance(prev_ref) and type_cat(str(prev_ref.getReturnType())) != "WIDE":
                        errors.append(f"@{off} {op} after {prev_ref.getReturnType()}")
                set_reg(ins.getRegisterA(), "WIDE")
            elif op == "MOVE_RESULT_OBJECT":
                if idx > 0 and RefIns.isInstance(insns[idx - 1]):
                    prev_ref = insns[idx - 1].getReference()
                    if MethodRef.isInstance(prev_ref) and type_cat(str(prev_ref.getReturnType())) != "OBJ":
                        errors.append(f"@{off} {op} after {prev_ref.getReturnType()}")
                set_reg(ins.getRegisterA(), "OBJ")
            elif op == "MOVE_EXCEPTION":
                set_reg(ins.getRegisterA(), "OBJ")
            elif op == "RETURN_VOID":
                if type_cat(ret_type) != "VOID":
                    errors.append(f"@{off} RETURN_VOID in method returning {ret_type}")
                fallthrough = False
            elif op == "RETURN":
                if type_cat(ret_type) != "INT":
                    errors.append(f"@{off} RETURN in method returning {ret_type}")
                check_reg(ins.getRegisterA(), "INT")
                fallthrough = False
            elif op == "RETURN_WIDE":
                if type_cat(ret_type) != "WIDE":
                    errors.append(f"@{off} RETURN_WIDE in method returning {ret_type}")
                check_reg(ins.getRegisterA(), "WIDE")
                fallthrough = False
            elif op == "RETURN_OBJECT":
                if type_cat(ret_type) != "OBJ":
                    errors.append(f"@{off} RETURN_OBJECT in method returning {ret_type}")
                check_reg(ins.getRegisterA(), "OBJ")
                fallthrough = False
            elif op in ("CONST_4", "CONST_16", "CONST", "CONST_HIGH16"):
                lit = ins.getNarrowLiteral() if NarrowLitIns.isInstance(ins) else 1
                set_reg(ins.getRegisterA(), "ZERO" if lit == 0 else "INT")
            elif op.startswith("CONST_WIDE"):
                set_reg(ins.getRegisterA(), "WIDE")
            elif op in ("CONST_STRING", "CONST_STRING_JUMBO", "CONST_CLASS", "NEW_INSTANCE"):
                set_reg(ins.getRegisterA(), "OBJ")
            elif op in ("MONITOR_ENTER", "MONITOR_EXIT", "CHECK_CAST"):
                check_reg(ins.getRegisterA(), "OBJ")
            elif op in ("INSTANCE_OF", "ARRAY_LENGTH"):
                check_reg(ins.getRegisterB(), "OBJ")
                set_reg(ins.getRegisterA(), "INT")
            elif op == "NEW_ARRAY":
                check_reg(ins.getRegisterB(), "INT")
                set_reg(ins.getRegisterA(), "OBJ")
            elif op == "THROW":
                check_reg(ins.getRegisterA(), "OBJ")
                fallthrough = False
            elif op in ("GOTO", "GOTO_16", "GOTO_32"):
                targets.append(off + ins.getCodeOffset())
                fallthrough = False
            elif op in ("PACKED_SWITCH", "SPARSE_SWITCH"):
                check_reg(ins.getRegisterA(), "INT")
                p_off = off + ins.getCodeOffset()
                if p_off in off_to_idx and SwitchIns.isInstance(insns[off_to_idx[p_off]]):
                    for elem in insns[off_to_idx[p_off]].getSwitchElements():
                        targets.append(off + elem.getOffset())
            elif op.startswith("CMP"):
                is_w = ("LONG" in op or "DOUBLE" in op)
                check_reg(ins.getRegisterB(), "WIDE" if is_w else "INT")
                check_reg(ins.getRegisterC(), "WIDE" if is_w else "INT")
                set_reg(ins.getRegisterA(), "INT")
            elif op in ("IF_EQ", "IF_NE"):
                ra, rb = ins.getRegisterA(), ins.getRegisterB()
                ca, cb = state[ra], state[rb]
                if not ((is_int_ok(ca) and is_int_ok(cb)) or (is_obj_ok(ca) and is_obj_ok(cb))):
                    errors.append(f"@{off} {op}: incompatible types v{ra}={ca} vs v{rb}={cb}")
                targets.append(off + ins.getCodeOffset())
            elif op in ("IF_LT", "IF_GE", "IF_GT", "IF_LE"):
                check_reg(ins.getRegisterA(), "INT")
                check_reg(ins.getRegisterB(), "INT")
                targets.append(off + ins.getCodeOffset())
            elif op in ("IF_EQZ", "IF_NEZ"):
                ra = ins.getRegisterA()
                if not (is_int_ok(state[ra]) or is_obj_ok(state[ra])):
                    errors.append(f"@{off} {op}: invalid type v{ra}={state[ra]}")
                targets.append(off + ins.getCodeOffset())
            elif op in ("IF_LTZ", "IF_GEZ", "IF_GTZ", "IF_LEZ"):
                check_reg(ins.getRegisterA(), "INT")
                targets.append(off + ins.getCodeOffset())
            elif op.startswith("AGET"):
                check_reg(ins.getRegisterB(), "OBJ")
                check_reg(ins.getRegisterC(), "INT")
                set_reg(ins.getRegisterA(), "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT"))
            elif op.startswith("APUT"):
                check_reg(ins.getRegisterB(), "OBJ")
                check_reg(ins.getRegisterC(), "INT")
                check_reg(ins.getRegisterA(), "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT"))
            elif op.startswith("IGET"):
                check_reg(ins.getRegisterB(), "OBJ")
                exp = "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT")
                if type_cat(str(ins.getReference().getType())) != exp:
                    errors.append(f"@{off} {op}: field type mismatch")
                set_reg(ins.getRegisterA(), exp)
            elif op.startswith("IPUT"):
                check_reg(ins.getRegisterB(), "OBJ")
                exp = "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT")
                if type_cat(str(ins.getReference().getType())) != exp:
                    errors.append(f"@{off} {op}: field type mismatch")
                check_reg(ins.getRegisterA(), exp)
            elif op.startswith("SGET"):
                exp = "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT")
                if type_cat(str(ins.getReference().getType())) != exp:
                    errors.append(f"@{off} {op}: field type mismatch")
                set_reg(ins.getRegisterA(), exp)
            elif op.startswith("SPUT"):
                exp = "WIDE" if "WIDE" in op else ("OBJ" if "OBJECT" in op else "INT")
                if type_cat(str(ins.getReference().getType())) != exp:
                    errors.append(f"@{off} {op}: field type mismatch")
                check_reg(ins.getRegisterA(), exp)
            elif op.startswith("INVOKE_"):
                ref = ins.getReference()
                expected_slots = [] if "STATIC" in op else ["OBJ"]
                for p in ref.getParameterTypes():
                    cat = type_cat(str(p))
                    expected_slots.extend(["WIDE_LO", "WIDE_HI"] if cat == "WIDE" else [cat])
                if RegRange.isInstance(ins):
                    sr = ins.getStartRegister()
                    passed = [sr + i for i in range(ins.getRegisterCount())]
                else:
                    getters = [ins.getRegisterC, ins.getRegisterD, ins.getRegisterE, ins.getRegisterF, ins.getRegisterG]
                    passed = [getters[i]() for i in range(ins.getRegisterCount())]
                if len(passed) != len(expected_slots):
                    errors.append(f"@{off} {op} {ref}: arg count {len(passed)} != {len(expected_slots)}")
                else:
                    i = 0
                    while i < len(expected_slots):
                        es, r = expected_slots[i], passed[i]
                        if es == "WIDE_LO":
                            if r + 1 != passed[i + 1]:
                                errors.append(f"@{off} {op}: non-contiguous wide regs")
                            check_reg(r, "WIDE")
                            i += 2
                        else:
                            check_reg(r, es)
                            i += 1
            elif op.startswith("FILLED_NEW_ARRAY"):
                pass
            elif TwoReg.isInstance(ins):
                ra, rb = ins.getRegisterA(), ins.getRegisterB()
                if "2ADDR" in op:
                    is_w = ("LONG" in op or "DOUBLE" in op)
                    check_reg(ra, "WIDE" if is_w else "INT")
                    check_reg(rb, "INT" if ("SHL_LONG" in op or "SHR_LONG" in op or "USHR_LONG" in op) else ("WIDE" if is_w else "INT"))
                    set_reg(ra, "WIDE" if is_w else "INT")
                elif "_TO_" in op:
                    src_t, dst_t = op.split("_TO_")
                    check_reg(rb, "WIDE" if src_t in ("LONG", "DOUBLE") else "INT")
                    set_reg(ra, "WIDE" if dst_t in ("LONG", "DOUBLE") else "INT")
                else:
                    is_w = ("LONG" in op or "DOUBLE" in op)
                    check_reg(rb, "WIDE" if is_w else "INT")
                    set_reg(ra, "WIDE" if is_w else "INT")
            elif ThreeReg.isInstance(ins):
                ra, rb, rc = ins.getRegisterA(), ins.getRegisterB(), ins.getRegisterC()
                is_w = ("LONG" in op or "DOUBLE" in op)
                check_reg(rb, "WIDE" if is_w else "INT")
                check_reg(rc, "INT" if ("SHL_LONG" in op or "SHR_LONG" in op or "USHR_LONG" in op) else ("WIDE" if is_w else "INT"))
                set_reg(ra, "WIDE" if is_w else "INT")

            if fallthrough and idx + 1 < len(insns):
                targets.append(offsets[idx + 1])

            for t_off in targets:
                if t_off not in off_to_idx:
                    errors.append(f"@{off} {op}: invalid branch target {t_off}")
                    continue
                t_idx = off_to_idx[t_off]
                merged = tuple(state) if in_states[t_idx] is None else tuple(
                    merge_reg(a, b) for a, b in zip(in_states[t_idx], state)
                )
                if merged != in_states[t_idx]:
                    in_states[t_idx] = merged
                    worklist.append(t_idx)

        return sorted(set(errors))

    patched_prefixes = (
        "Lcom/thegwchr/",
        "Lro/stefan/",
        "Lcom/openiv/",
    )

    total_classes = 0
    total_methods = 0
    errors_found = []

    for ctype, d1, d2 in duplicate_classes:
        errors_found.append((f"{d1}+{d2}", ctype, [f"Duplicate class definition across {d1} and {d2}"]))

    for dex_name, dex in dex_files:
        for cls in dex.getClasses():
            ctype = str(cls.getType())
            if ctype.startswith(patched_prefixes):
                total_classes += 1
                for m in cls.getMethods():
                    total_methods += 1
                    errs = verify_method(m)
                    if errs:
                        sig = f"{ctype}->{m.getName()}({''.join(str(p) for p in m.getParameterTypes())}){m.getReturnType()}"
                        errors_found.append((dex_name, sig, errs))

    print(f"  [DEX Verifier] Audited {total_classes} patched/target classes ({total_methods} methods): {len(errors_found)} error(s)")
    for dex_name, sig, errs in errors_found:
        print(f"    [FAIL] {dex_name} :: {sig}")
        for e in errs:
            print(f"      - {e}")

    return len(errors_found)


if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("releases/GTAV_Mobile_S23Ultra_Optimized_v1.73.0.apk")
    rc = verify_apk_dex(target)
    sys.exit(1 if rc > 0 else 0)
