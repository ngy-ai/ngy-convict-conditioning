"""把第二部 61 张生成图整理成 App 用的剪影资产。

源图是 2048×2048 的白底棕色剪影；这里统一缩到 1024×1024，
把主体压成 #5B3A24，背景压成纯白，输出到 assets/move_figures/。

用法：
    python tool/import_cc2_figures.py
"""

from pathlib import Path

import numpy as np
from PIL import Image

MEDIA = Path("C:/Users/admin/.elo/media-runtime/verified-media")
OUT = Path(__file__).resolve().parent.parent / "assets" / "move_figures"
BROWN = np.array([0x5B, 0x3A, 0x24], dtype=np.uint8)

# (体系, 式次): 源图 sha256
SOURCES = {
    ("hanging", 1): "cc6768acaa2aa057e609b52bbe85471f46ad2d0bd4093a2f9aa1004f1961b2bb",
    ("hanging", 2): "9700dbafe7c32cfd7e15078cbd78ed193ae99eb6d31e5a2552c0e6a1a28e8a66",
    ("hanging", 3): "bc5d7c6c2a7eb673f1dd6fec89daea1fc518508ecac54ad2c26453237f7341d5",
    ("hanging", 4): "156d9b918049e1b74337d0a7b48f039444d0c27624d76096361c360dd8213c8f",
    ("hanging", 5): "d1e4e457dbd1e72ea1d6c30179f93ffdad85840da7110c53f7b4d17f39ce3d71",
    ("hanging", 6): "95d9c2af4b823f3d665047fe0ee10b6a2a8554198e08c22cddbd9c1ef8182480",
    ("hanging", 7): "85c29c01c062a9ab442c078bae1962ba76c724cb16e9e68cb2b68e82ec74f4a3",
    ("hanging", 8): "30c03d7eaf45d023b46826f8b6c3ffa6d0b78dff8fec8125c1a188f936fe48f4",
    ("fingertipPushup", 1): "588775a550aa8af99251ac98cd59c124b4dc4865f851317a774d7c88148daba2",
    ("fingertipPushup", 2): "a28b8971b1c4bb7ac2ded61c6b56693153606262ec60db6a139ee2fa755c1228",
    ("fingertipPushup", 3): "7dc1c89bca3e122245365d90e3a65a35a0fe3e9d836cb3b15cb1aeaabdf7955f",
    ("fingertipPushup", 4): "6031db9e2bf0c9625068715fa4d0eecfbe0d440ad38899f75331b50a80486ddd",
    ("fingertipPushup", 5): "df48d901a776dd213f6ef7a4d39f2818482839058560164dc52beea206d84138",
    ("fingertipPushup", 6): "4c590ab3a5162929bbd6e807c49ae4d61e9d3f881719679c7e69ae1c4147b23b",
    ("fingertipPushup", 7): "15514f4bfbfaefae782005ae69d8ced9851397441dfe39b6bddfb951cf802332",
    ("fingertipPushup", 8): "d1d1171170689c918599b2a26ac16796dc5837b95023514b7f5b51a06dfade6b",
    ("fingertipPushup", 9): "d2203d847f60911b1c18ac9d1a0e0deecd9473eff4bc4fa3451f921a0dcaff5f",
    ("fingertipPushup", 10): "5d17dd7cd4b2e33327ecfc62e0cc76b5c79044b3765409de655ff22a402c0a74",
    ("flag", 1): "a9b7da5d36c34b3097dbfb59ffa647e61df45dd543647a8ea6b11f8d5c7da2b4",
    ("flag", 2): "ee939b935c03ddcb3f9f0f70840caea78b28679b7818cdd2adf53713c32b1a4f",
    ("flag", 3): "232f78bf46f604a06be0961d335e73b7d5a70e615c997548a8fba212307e014d",
    ("flag", 4): "23ed90518b15ba518534347e39082507462fb39b8af95fc331caf0afb4548186",
    ("flag", 5): "c8e80e02e1555d7cc3fd7dff320ed8e72a0356cd9ebb69e756207f8568ad9fcc",
    ("flag", 6): "88f1d13abc149f626b31808f0c3dd1bf340ec74942d9dccca2ea5d77fc3e9ef9",
    ("flag", 7): "5b017d855b7f380a17bc8f7ad0c310cb19eb9a257d8fb4cfc9dc4b99beb328ec",
    ("flag", 8): "a04106ece7a74954b7a7195e58cec4f0055b3cc1bec6535e0857f994443024ab",
    ("flagRaise", 1): "38b2d7b48b7889a0ca72f0b3b31517abdf3db7ac78e7dd5035f708cad9cf2c18",
    ("flagRaise", 2): "0c8ce94ac5503a85196cbaac10f0bb1f06946b681011b467a45d623662645582",
    ("flagRaise", 3): "936da9c6030cc784ac4adc08afe23a7ac18022502e0e916705bee00697aebc43",
    ("flagRaise", 4): "1ea06402a43b5018c3eb3fbbedfd2a343082c9abf3fc155e978d48b5453c3ae8",
    ("flagRaise", 5): "f8fb83f2d3f973cccf8f4b2d2381b040c1b03a2ad5f2d0ddd34189430c73325f",
    ("flagRaise", 6): "b4f8229d847284050373162f47d792c0a8658b8ce0fc3f7598ef1490e4e8dd98",
    ("flagRaise", 7): "f10da8f1b84288977d2bf697b304f01e00b24a0d1d38f09fb4c9570125a10ee7",
    ("flagRaise", 8): "d747051b705a49af51f7ace2e9bc35580279a52800a70463129493208941b8f5",
    ("neck", 1): "d0dd6d045fba663927fa32acd87fd4110fb418b14839e6afcbda99eaf67ea3d7",
    ("neck", 2): "a65dfebd3b5724f77e78a307962aa6f7d64633f60b3334c6c1acf4c787408421",
    ("neck", 3): "a4527c8f50e66880021c9328058d23216ec8c08f6968de632ec1e6569eea6fb2",
    ("neck", 4): "9bde4b4bd20b3737952a730f85113e2ff555fd0fb443e418febe64f458c46d00",
    ("calf", 1): "c556d8aa717dca80a82ee41d51b7d8a419382c51c63882ce8ad6868890cb05d3",
    ("calf", 2): "64e059966d749c1bde40f00fce76b8fdc7497a4deca0afb8d26fbe47172787b8",
    ("calf", 3): "fd4bb7c2e1f0f3e6e024369399d146b2b99c8b27dbf11717121152e80e716a9f",
    ("calf", 4): "2100bba8bb61c13597e278c0afb7c0c3695384a8d2367948879b9141a66a07e2",
    ("calf", 5): "033d326e5862d1ee0d09cbe438a9b235b8206344f99e708eb5c6c8d427951017",
    ("calf", 6): "47eeb740dd3427f666b12a900b28e09d209dfffb7cb6dc37e8a3d24e477ff07f",
    ("calf", 7): "d7f85843876da8afc8d44ef66ce4b2dadc2aea53d487ad5e7628632681a04901",
    ("calf", 8): "8dbc11d34591a193defd3c4e299b31aa00fe62b53892087b86b45029de9a3c40",
    ("bridgeTrifecta", 1): "9d5ca72f4b2f912a5b45827f3b40d1d313184e2b182a4e07082fae6fd95e9188",
    ("bridgeTrifecta", 2): "6309498e7a66de8232e5d74d09932e65fec9c0cb8b5dfbf35425726c085114ae",
    ("bridgeTrifecta", 3): "5a70112b8b494af13315d091ef3a371beda3ba7c6baf5dcfc1d1481b161e161a",
    ("bridgeTrifecta", 4): "25d2ff60ef0143028b71ba08bfbbedc8babfc0e5c95f6db394c7e4318f14d9cd",
    ("bridgeTrifecta", 5): "b5d4764c1b692ccbe8ce397948b25c247e8bebaf14422e93dafa95ce2f036f31",
    ("lSit", 1): "c7dcb37bc5c304b5ef1c471b4c7fca02f695c4e4432461af18d949a8983101b1",
    ("lSit", 2): "2a38fd31d5bd773e6eae1aa8e764de4be767bd9dfbec988581c97a4b29588042",
    ("lSit", 3): "1c5c4c7b384bce45fa03abbdf833bdbd3311149ddd30f9f7f3aed3b1a3385e4b",
    ("lSit", 4): "aa36f88ca672cb83fcaa22ec9e30bfd8b17574c421b746c7bab1a85d32909b19",
    ("lSit", 5): "5b8cfe6362c7c305b41d435c0b18be748bb1ca554cbb564c3a972c426a216e53",
    ("twist", 1): "ea44cd2d4d68e8482a3882bf964297b2f6cbe0c50d288655048c94c040bf67d7",
    ("twist", 2): "f902fd6721fb9e8a0efdb4d8c80c7162a2ccb582c42abfb7e2c7bcf014a6ca6d",
    ("twist", 3): "9026d6913146bd1ff121b3db2ce09d0954a2697b85b346c74181119fcd4965c1",
    ("twist", 4): "568c27f5c6a285664b49be873f939a3f250abe1a52613576e1cc3c99f545af65",
    ("twist", 5): "cd0c016f2bd4f3da818c0f77dd24e3b3d5efacdf8ec0f8a698a1b0d8860b02f2",
}


def normalize(source: Path, target: Path) -> None:
    image = Image.open(source).convert("RGB").resize((1024, 1024), Image.LANCZOS)
    pixels = np.asarray(image).astype(np.float32)
    r, g, b = pixels[..., 0], pixels[..., 1], pixels[..., 2]
    luminance = pixels.mean(axis=2)
    brownish = (r - b > 12) & (r >= g) & (g >= b) & (luminance < 160)
    background = (
        (np.abs(r - g) < 10) & (np.abs(g - b) < 10) & (luminance >= 250)
    )
    out = pixels.copy()
    out[brownish] = BROWN
    out[background] = 255
    Image.fromarray(out.astype(np.uint8)).save(target)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    missing = []
    for (discipline, level), sha in SOURCES.items():
        source = MEDIA / f"{sha}.png"
        if not source.exists():
            missing.append(str(source))
            continue
        target = OUT / f"{discipline}-{level}.png"
        normalize(source, target)
        print(f"{target.name:<26} {target.stat().st_size / 1024:.0f} KB")
    if missing:
        raise SystemExit("missing sources:\n" + "\n".join(missing))
    print(f"done {len(SOURCES)} figures")


if __name__ == "__main__":
    main()
