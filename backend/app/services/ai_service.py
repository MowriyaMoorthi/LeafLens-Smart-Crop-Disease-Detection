import json
from pathlib import Path

import numpy as np
import tensorflow as tf
from PIL import Image


# ---------------------------------------------------------
# Paths
# ---------------------------------------------------------

BACKEND_DIR = Path(__file__).resolve().parents[2]
PROJECT_DIR = BACKEND_DIR.parent

MODEL_PATH = (
    PROJECT_DIR
    / "ai_model"
    / "models"
    / "plant_disease_efficientnetb0_final.keras"
)

LABELS_PATH = (
    PROJECT_DIR
    / "ai_model"
    / "models"
    / "class_labels.json"
)


# ---------------------------------------------------------
# Model configuration
# ---------------------------------------------------------

IMG_SIZE = 224


# ---------------------------------------------------------
# Load model and labels
# ---------------------------------------------------------

if not MODEL_PATH.exists():
    raise FileNotFoundError(
        f"AI model not found: {MODEL_PATH}"
    )

if not LABELS_PATH.exists():
    raise FileNotFoundError(
        f"Class labels not found: {LABELS_PATH}"
    )


model = tf.keras.models.load_model(MODEL_PATH)

with open(LABELS_PATH, "r", encoding="utf-8") as file:
    class_labels = json.load(file)


# ---------------------------------------------------------
# Get model components
# ---------------------------------------------------------

# Your saved model structure is:
#
# Input
#   ↓
# Data Augmentation
#   ↓
# EfficientNetB0
#   ↓
# GlobalAveragePooling2D
#   ↓
# Dropout
#   ↓
# Disease Prediction
#
# The EfficientNetB0 layer produces:
# (None, 7, 7, 1280)

EFFICIENTNET_MODEL = model.get_layer("efficientnetb0")

GLOBAL_POOL_LAYER = model.get_layer(
    "global_average_pooling2d"
)

DROPOUT_LAYER = model.get_layer(
    "dropout"
)

CLASSIFIER_LAYER = model.get_layer(
    "disease_prediction"
)

GRADCAM_LAYER = EFFICIENTNET_MODEL


# ---------------------------------------------------------
# Image preprocessing
# ---------------------------------------------------------

def _load_image(image_path: str) -> np.ndarray:
    """Load and resize image for the AI model."""

    image = Image.open(
        image_path
    ).convert("RGB")

    image = image.resize(
        (IMG_SIZE, IMG_SIZE)
    )

    image_array = np.array(
        image,
        dtype=np.float32,
    )

    image_array = np.expand_dims(
        image_array,
        axis=0,
    )

    return image_array


# ---------------------------------------------------------
# Prediction
# ---------------------------------------------------------

def predict_disease(image_path: str) -> dict:
    """Predict crop disease from a leaf image."""

    image_array = _load_image(
        image_path
    )

    predictions = model.predict(
        image_array,
        verbose=0,
    )[0]

    predicted_index = int(
        np.argmax(predictions)
    )

    confidence = float(
        predictions[predicted_index]
    )

    disease_name = class_labels[
        predicted_index
    ]

    return {
        "disease": disease_name,
        "confidence": round(
            confidence * 100,
            2,
        ),
        "class_index": predicted_index,
    }


# ---------------------------------------------------------
# Grad-CAM
# ---------------------------------------------------------

def generate_gradcam(
    image_path: str,
    output_path: str,
    class_index: int | None = None,
) -> dict:
    """
    Generate a Grad-CAM heatmap for the predicted disease.

    Grad-CAM highlights image regions that contributed
    strongly to the selected disease prediction.
    """

    image_array = _load_image(
        image_path
    )

    input_tensor = tf.convert_to_tensor(
        image_array,
        dtype=tf.float32,
    )

    # -----------------------------------------------------
    # Run EfficientNetB0 and calculate prediction
    # -----------------------------------------------------

    with tf.GradientTape() as tape:

        # Get EfficientNet feature maps.
        # Shape: (1, 7, 7, 1280)
        conv_outputs = EFFICIENTNET_MODEL(
            input_tensor,
            training=False,
        )

        # Tell GradientTape to track these feature maps.
        tape.watch(conv_outputs)

        # Continue through the original classifier layers.
        pooled_features = GLOBAL_POOL_LAYER(
            conv_outputs
        )

        dropped_features = DROPOUT_LAYER(
            pooled_features,
            training=False,
        )

        predictions = CLASSIFIER_LAYER(
            dropped_features
        )

        # If class index wasn't provided, use the
        # model's highest prediction.
        if class_index is None:
            class_index = int(
                tf.argmax(predictions[0])
            )

        class_score = predictions[
            :, class_index
        ]

    # -----------------------------------------------------
    # Calculate gradients
    # -----------------------------------------------------

    gradients = tape.gradient(
        class_score,
        conv_outputs,
    )

    if gradients is None:
        raise RuntimeError(
            "Unable to calculate Grad-CAM gradients."
        )

    # -----------------------------------------------------
    # Global average pooling of gradients
    # -----------------------------------------------------

    pooled_gradients = tf.reduce_mean(
        gradients,
        axis=(1, 2),
    )

    # Remove batch dimension
    conv_outputs = conv_outputs[0]

    pooled_gradients = pooled_gradients[0]

    # -----------------------------------------------------
    # Weighted combination of feature maps
    # -----------------------------------------------------

    heatmap = tf.reduce_sum(
        conv_outputs * pooled_gradients,
        axis=-1,
    )

    # ReLU
    heatmap = tf.maximum(
        heatmap,
        0,
    )

    # -----------------------------------------------------
    # Normalize heatmap
    # -----------------------------------------------------

    max_value = tf.reduce_max(
        heatmap
    )

    if float(max_value) > 0:
        heatmap = (
            heatmap / max_value
        )

    heatmap = heatmap.numpy()

    # -----------------------------------------------------
    # Load original image
    # -----------------------------------------------------

    original_image = Image.open(
        image_path
    ).convert("RGB")

    original_width, original_height = (
        original_image.size
    )

    # -----------------------------------------------------
    # Resize heatmap
    # -----------------------------------------------------

    heatmap_image = Image.fromarray(
        np.uint8(
            heatmap * 255
        )
    )

    heatmap_image = heatmap_image.resize(
        (
            original_width,
            original_height,
        ),
        Image.Resampling.BILINEAR,
    )

    heatmap_array = np.array(
        heatmap_image,
        dtype=np.float32,
    )

    # -----------------------------------------------------
    # Create heatmap
    # -----------------------------------------------------

    red = heatmap_array

    green = heatmap_array * 0.5

    blue = np.zeros_like(
        heatmap_array
    )

    color_map = np.stack(
        [
            red,
            green,
            blue,
        ],
        axis=-1,
    )

    # -----------------------------------------------------
    # Original image array
    # -----------------------------------------------------

    original_array = np.array(
        original_image,
        dtype=np.float32,
    )

    # -----------------------------------------------------
    # Overlay heatmap
    # -----------------------------------------------------

    overlay = (
        original_array * 0.55
        + color_map * 0.45
    )

    overlay = np.clip(
        overlay,
        0,
        255,
    ).astype(np.uint8)

    overlay_image = Image.fromarray(
        overlay
    )

    # -----------------------------------------------------
    # Save Grad-CAM image
    # -----------------------------------------------------

    output_file = Path(
        output_path
    )

    output_file.parent.mkdir(
        parents=True,
        exist_ok=True,
    )

    overlay_image.save(
        output_file,
        format="JPEG",
        quality=95,
    )

    # -----------------------------------------------------
    # Return information
    # -----------------------------------------------------

    return {
        "class_index": class_index,
        "disease": class_labels[
            class_index
        ],
        "gradcam_layer": EFFICIENTNET_MODEL.name,
        "feature_map_shape": [
            int(conv_outputs.shape[0]),
            int(conv_outputs.shape[1]),
            int(conv_outputs.shape[2]),
        ],
        "heatmap_generated": True,
        "output_path": str(
            output_file
        ),
    }