# Qwen-Image editing client for the EVO-X2 gateway (gufo-image backend).
#
#   POST {base}/v1/images/edits -> multipart form (image[] + background)
#
# The gateway URL below is substituted by the Nix module; GUFO_URL and
# GUFO_MODEL override it and the model at runtime.

import argparse
import base64
import io
import os
import functools
import math
from PIL import Image
import requests

# Backend config: baked in by Nix, overridable via the environment
GUFO_URL = os.getenv(
    "GUFO_URL",
    "@gatewayUrl@",
).rstrip("/")
GUFO_MODEL = os.getenv("GUFO_MODEL", "qwen-image-2.1-turbo")

# Matches _gimp-ai.py canvas constraints and aspect ratios
SIZE_MULTIPLE = 32
MAX_SIDE = 4096
MAX_PIXELS = 4_000_000
ASPECT_RATIOS = ("1:1", "4:3", "3:4", "3:2", "2:3", "16:9", "9:16")


def ratio_size(ratio: str) -> tuple[int, int]:
    a, b = (int(part) for part in str(ratio).split(":"))
    if a < 1 or b < 1:
        return (SIZE_MULTIPLE, SIZE_MULTIPLE)
    divisor = math.gcd(a, b)
    a, b = a // divisor, b // divisor

    step = math.lcm(
        SIZE_MULTIPLE // math.gcd(a, SIZE_MULTIPLE),
        SIZE_MULTIPLE // math.gcd(b, SIZE_MULTIPLE),
    )
    limit = min(
        MAX_SIDE // a,
        MAX_SIDE // b,
        int(math.sqrt(MAX_PIXELS / (a * b))),
    )
    k = max(step, limit - limit % step)
    return (a * k, b * k)


@functools.lru_cache(maxsize=None)
def all_ratio_sizes() -> dict[str, tuple[int, int]]:
    return {ratio: ratio_size(ratio) for ratio in ASPECT_RATIOS}


def best_ratio(w: int, h: int, sizes: dict[str, tuple[int, int]]) -> str:
    aspect = float(w) / float(h)
    return min(
        sizes,
        key=lambda r: abs(
            math.log(aspect) - math.log(sizes[r][0] / sizes[r][1])
        ),
    )


def fit_with_transparent_padding(
    image_path: str,
) -> tuple[str, io.BytesIO, tuple[int, int]]:
    sizes = all_ratio_sizes()
    with Image.open(image_path) as img:
        rgba = img.convert("RGBA")
        src_w, src_h = rgba.size
        ratio = best_ratio(src_w, src_h, sizes)
        tw, th = sizes[ratio]

        scale = min(tw / float(src_w), th / float(src_h))
        sw = max(1, min(tw, int(round(src_w * scale))))
        sh = max(1, min(th, int(round(src_h * scale))))
        resized = (
            rgba.resize((sw, sh), Image.Resampling.LANCZOS)
            if (sw, sh) != (src_w, src_h)
            else rgba
        )

        canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
        pad_x = (tw - sw) // 2
        pad_y = (th - sh) // 2
        canvas.paste(resized, (pad_x, pad_y), resized)

        buf = io.BytesIO()
        canvas.save(buf, format="PNG")
        buf.seek(0)

        stem = os.path.splitext(os.path.basename(image_path))[0]
        return f"{stem}_{ratio.replace(':', 'x')}.png", buf, (tw, th)


def edit_images(
    prompt: str,
    image_paths: list[str],
    output_path: str,
    base_url: str = GUFO_URL,
    model: str = GUFO_MODEL,
) -> None:
    files = []
    buffers = []
    target_size = None

    try:
        for path in image_paths:
            upload_name, buf, dims = fit_with_transparent_padding(path)
            if target_size is None:
                target_size = dims
            buffers.append(buf)
            files.append(("image[]", (upload_name, buf, "image/png")))

        tw, th = target_size or (2048, 2048)
        response = requests.post(
            f"{base_url}/v1/images/edits",
            data={
                "model": model,
                "prompt": prompt,
                "size": f"{tw}x{th}",
                "background": "transparent",
            },
            files=files,
            timeout=900,
        )
        response.raise_for_status()
    finally:
        for buf in buffers:
            buf.close()

    b64_data = response.json()["data"][0]["b64_json"]
    with open(output_path, "wb") as out:
        out.write(base64.b64decode(b64_data))


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Edit images via Gufo Qwen-Image-2.1"
    )
    parser.add_argument("-p", "--prompt", required=True, help="Editing prompt")
    parser.add_argument(
        "-i",
        "--images",
        nargs="+",
        required=True,
        help="Input image paths in reference order",
    )
    parser.add_argument(
        "-o", "--output", default="output.png", help="Output image path"
    )
    return parser.parse_args()


if __name__ == "__main__":
    args = parse_args()
    edit_images(args.prompt, args.images, args.output)
    print(f"Saved {args.output}")
