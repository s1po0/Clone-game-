#!/usr/bin/env python3
"""
End-to-end builder for GTA V Mobile — Samsung Galaxy S23 Ultra Optimized Edition:
1. Applies native ARM64 + Smali + Manifest optimizations (/tmp/apk293)
2. Compiles APK with apktool 2.9.3
3. Aligns all uncompressed .so entries to 16KB (16384B) and resources.arsc to 4B
4. Signs with APK Signature Scheme v1 + v2 + v3 via official Google apksigner 0.9
5. Verifies v1/v2/v3 signatures, 16KB alignment, and Dalvik/DEX class decompilation
"""
import os
import struct
import subprocess
import sys
import zipfile
import jdk4py

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
APK_DIR = "/tmp/apk293"
RAW_APK = "/tmp/gtav_s23u_unaligned.apk"
ALIGNED_APK = "/tmp/gtav_s23u_aligned.apk"
KEYSTORE = "/tmp/s23u_release.jks"
OUT_APK = os.path.join(REPO_ROOT, "releases", "GTAV_Mobile_S23Ultra_Optimized_v1.73.0.apk")

APKTOOL_JAR = "/tmp/tools/signers/postar-apktool-node-0.3.4.tgz/package/lib/apktool.jar"
APKSIGNER_JAR = "/tmp/tools/signers/postar-apktool-node-0.3.4.tgz/package/lib/apksigner.jar"


def align_apk_16k(src_apk: str, dst_apk: str) -> None:
    """
    Rewrites ZIP archive with exact 16384-byte data alignment for uncompressed .so
    files and 4-byte alignment for all other uncompressed entries (e.g. resources.arsc),
    using standard Android zipalign 0xD935 extra-field padding.
    """
    if os.path.exists(dst_apk):
        os.remove(dst_apk)

    with zipfile.ZipFile(src_apk, "r") as zin, zipfile.ZipFile(dst_apk, "w") as zout:
        for info in zin.infolist():
            # Skip any pre-existing META-INF signature files before fresh signing
            upper = info.filename.upper()
            if upper.startswith("META-INF/") and (
                upper.endswith(".SF") or upper.endswith(".RSA") or
                upper.endswith(".DSA") or upper.endswith(".EC") or
                upper == "META-INF/MANIFEST.MF"
            ):
                continue

            data = zin.read(info.filename)
            new_info = zipfile.ZipInfo(filename=info.filename, date_time=(2025, 1, 1, 0, 0, 0))
            new_info.compress_type = info.compress_type
            new_info.external_attr = info.external_attr
            new_info.create_system = info.create_system

            if info.compress_type == zipfile.ZIP_STORED:
                align = 16384 if info.filename.endswith(".so") else 4
                cur_offset = zout.fp.tell()
                fname_bytes = new_info.filename.encode("utf-8")
                # Local file header fixed length = 30 bytes + filename_len + extra_len
                base_data_offset = cur_offset + 30 + len(fname_bytes)
                rem = base_data_offset % align
                pad_needed = (align - rem) % align
                if pad_needed > 0:
                    if pad_needed < 4:
                        pad_needed += align
                    # Construct valid ZIP extra field TLV: header_id=0xD935, data_size=pad_needed-4
                    new_info.extra = struct.pack("<HH", 0xD935, pad_needed - 4) + (b"\x00" * (pad_needed - 4))
                else:
                    new_info.extra = b""
            else:
                new_info.extra = b""

            zout.writestr(new_info, data, compress_type=info.compress_type)


def verify_alignment(apk_path: str) -> None:
    with open(apk_path, "rb") as raw_f, zipfile.ZipFile(apk_path, "r") as zf:
        so_count = 0
        for info in zf.infolist():
            if info.compress_type == zipfile.ZIP_STORED:
                raw_f.seek(info.header_offset)
                lh = raw_f.read(30)
                sig, _, _, _, _, _, _, _, _, fn_len, ex_len = struct.unpack("<IHHHHHIIIHH", lh)
                assert sig == 0x04034B50, f"Bad local header sig for {info.filename}"
                data_offset = info.header_offset + 30 + fn_len + ex_len
                if info.filename.endswith(".so"):
                    assert data_offset % 16384 == 0, f"{info.filename} not 16KB aligned ({data_offset})"
                    so_count += 1
                else:
                    assert data_offset % 4 == 0, f"{info.filename} not 4B aligned ({data_offset})"
        print(f"  [OK] Alignment verified: {so_count} native .so libraries 16KB-aligned, all STORED entries 4B-aligned")


def ensure_keystore(java_bin_dir: str) -> None:
    if os.path.exists(KEYSTORE):
        return
    keytool = os.path.join(java_bin_dir, "keytool")
    subprocess.run([
        keytool, "-genkeypair", "-v",
        "-keystore", KEYSTORE,
        "-storetype", "JKS",
        "-alias", "s23ultra",
        "-keyalg", "RSA", "-keysize", "2048",
        "-validity", "10000",
        "-storepass", "gtavs23ultra",
        "-keypass", "gtavs23ultra",
        "-dname", "CN=GTA V S23 Ultra Edition, OU=Mobile Performance, O=CloneGame, L=Erbil, C=IQ",
    ], check=True)


def main() -> None:
    java = str(jdk4py.JAVA)
    java_bin_dir = os.path.dirname(java)
    os.makedirs(os.path.dirname(OUT_APK), exist_ok=True)

    print("=== [1/5] Applying S23 Ultra & Mobile Optimizations ===")
    subprocess.run([sys.executable, os.path.join(REPO_ROOT, "scripts", "apply_optimizations.py"), APK_DIR], check=True)

    print("=== [2/5] Building APK with apktool 2.9.3 ===")
    if os.path.exists(RAW_APK):
        os.remove(RAW_APK)
    subprocess.run([java, "-Xmx3g", "-jar", APKTOOL_JAR, "b", "-p", "/tmp/apkfw", APK_DIR, "-o", RAW_APK], check=True)

    print("=== [3/5] Aligning uncompressed .so to 16KB & resources.arsc to 4B ===")
    align_apk_16k(RAW_APK, ALIGNED_APK)
    verify_alignment(ALIGNED_APK)

    print("=== [4/5] Signing APK (Scheme v1 + v2 + v3) with Google apksigner 0.9 ===")
    ensure_keystore(java_bin_dir)
    subprocess.run([
        java, "-jar", APKSIGNER_JAR, "sign",
        "--ks", KEYSTORE,
        "--ks-key-alias", "s23ultra",
        "--ks-pass", "pass:gtavs23ultra",
        "--key-pass", "pass:gtavs23ultra",
        "--min-sdk-version", "24",
        "--v1-signing-enabled", "true",
        "--v2-signing-enabled", "true",
        "--v3-signing-enabled", "true",
        "--out", OUT_APK,
        ALIGNED_APK,
    ], check=True)

    print("=== [5/5] Verifying Final Signed APK & Dalvik Bytecode ===")
    verify_alignment(OUT_APK)
    subprocess.run([sys.executable, os.path.join(REPO_ROOT, "scripts", "verify_dex.py"), OUT_APK], check=True)
    out = subprocess.check_output([
        java, "-jar", APKSIGNER_JAR, "verify", "--min-sdk-version", "24", "--verbose", "--print-certs", OUT_APK
    ], text=True)
    print(out)
    print(f"SUCCESS: {OUT_APK} ({os.path.getsize(OUT_APK):,} bytes)")


if __name__ == "__main__":
    main()
