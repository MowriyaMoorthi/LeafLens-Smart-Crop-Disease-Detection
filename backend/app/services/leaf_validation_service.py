from PIL import Image
import io


def validate_leaf_image(image_bytes: bytes) -> tuple[bool, str]:
    """
    Basic leaf-image validation.

    This is a lightweight pre-check before disease classification.
    It is not a dedicated machine-learning leaf detector.
    """

    try:
        image = Image.open(io.BytesIO(image_bytes)).convert("RGB")
        image.thumbnail((256, 256))

        pixels = list(image.getdata())

        if not pixels:
            return False, "Unable to read the image."

        total_pixels = len(pixels)

        green_pixels = 0
        vegetation_pixels = 0

        for r, g, b in pixels:
            # Green-dominant pixels
            if g > r * 1.05 and g > b * 1.05:
                green_pixels += 1

            # Vegetation-like pixels
            if (
                g > 45
                and g > r * 0.85
                and g > b * 0.85
                and max(r, g, b) - min(r, g, b) > 20
            ):
                vegetation_pixels += 1

        green_ratio = green_pixels / total_pixels
        vegetation_ratio = vegetation_pixels / total_pixels

        # Basic acceptance rule
        if green_ratio >= 0.08 or vegetation_ratio >= 0.18:
            return True, "Leaf-like image detected."

        return (
            False,
            "Please upload a clear crop leaf image with good lighting.",
        )

    except Exception:
        return False, "Invalid or unreadable image."