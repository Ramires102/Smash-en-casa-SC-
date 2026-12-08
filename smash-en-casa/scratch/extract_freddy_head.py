from PIL import Image
import numpy as np
from collections import deque

src = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\.user_uploaded\media_1795396361964_6b751e67.png"
im = Image.open(src).convert("RGBA")
arr = np.array(im)
h, w, _ = arr.shape

# Let's inspect where the head outline is.
# We can create a mask where:
# 1. Background outside is y <= 186 and not part of the head.
# Let's write out arr to an image with an overlay so we can see exact boundaries.

# Head region is approximately:
# x from 18 to 225
# y from 16 to 186
# Anything outside this box is definitely background/banner!

mask = np.zeros((h, w), dtype=bool)

# Let's check each pixel in this bounding box:
# If y > 187, it's banner -> false
# If y < 16, it's above hat -> false
# If x < 18 or x > 225, it's outside -> false

# Now inside:
# We have:
# Hat: x in [65, 135], y in [16, 75]
# Left ear: x in [20, 68], y in [45, 95]
# Right ear: x in [155, 205], y in [45, 95]
# Face / Forehead: x in [50, 175], y in [60, 115]
# Eyes / Brows: x in [65, 160], y in [80, 115]
# Muzzle / Nose: x in [80, 185], y in [105, 145]
# Lower Jaw / Teeth / Mouth: x in [70, 180], y in [135, 186]

# Outside this in the bounding box:
# Rainbow rings: top-left arc, top-right arc
# Stars: left star at (25, 140), right star at (210, 140)
# Checkerboard: around (60, 150)
# Black medal background between rainbow and head outline

# Let's do a floodfill from the center of Freddy's head:
# Seeds:
seeds = [
    (115, 70),  # forehead
    (100, 45),  # hat
    (45, 70),   # left ear
    (180, 70),  # right ear
    (125, 125), # muzzle
    (120, 165), # inside mouth / jaw
    (105, 105), # left eye
    (140, 105), # right eye
    (135, 175), # chin
]

# Can we identify the black outline of Freddy's head?
# Let's print out what colors are between the head and rainbow ring.
print("Script template ready")
