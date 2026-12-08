from PIL import Image, ImageDraw, ImageFilter
import numpy as np
import math

def create_freddy_ssj3_logo():
    # Load clean head cutout
    head_src = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\scratch\freddy_head_clean.png"
    head_im = Image.open(head_src).convert("RGBA")
    
    # Target canvas size: 512x512 for ultra-crisp resolution, will downscale or save as 256x256
    W, H = 512, 512
    canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    
    # Scale and center Freddy's head
    # Original head crop size is approx 200x175
    # In 512x512, let's scale Freddy's head so it occupies the center (~240x210)
    # The SSJ3 hair will burst out all around him: top, left, right, and bottom!
    head_w = 250
    ratio = head_w / head_im.width
    head_h = int(head_im.height * ratio)
    head_scaled = head_im.resize((head_w, head_h), Image.Resampling.LANCZOS)
    
    # Center position for head
    head_x = (W - head_w) // 2 + 10  # slight offset to balance hat tilt
    head_y = (H - head_h) // 2 + 25  # leave room above for tall SSJ3 hair spikes!
    
    # We will build hair layers on an RGBA hair canvas
    hair_canvas = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(hair_canvas)
    
    # Hair colors (Dragon Ball Z / Super SSJ3 palette)
    C_OUTLINE = (15, 10, 5, 255)         # Bold black comic outline
    C_BASE_GOLD = (255, 204, 0, 255)     # Vibrant Super Saiyan gold
    C_SHADOW_GOLD = (215, 140, 0, 255)   # Rich deep amber shadow
    C_DEEP_SHADOW = (165, 95, 0, 255)    # Under-layer deep shadow
    C_HIGHLIGHT = (255, 245, 130, 255)   # Bright golden sheen
    C_SPARK_CYAN = (100, 225, 255, 255)  # Cyan SSJ3 bio-electricity
    C_SPARK_CORE = (255, 255, 255, 255)  # White lightning core
    
    # Helper to draw a stylized spiky anime hair strand with outline, shadow, and highlight
    def draw_hair_spike(poly_pts, shadow_pts=None, highlight_pts=None):
        # Base polygon
        draw.polygon(poly_pts, fill=C_BASE_GOLD, outline=C_OUTLINE, width=4)
        if shadow_pts:
            draw.polygon(shadow_pts, fill=C_SHADOW_GOLD)
            # Re-stroke outline along outer edges
            draw.line(poly_pts, fill=C_OUTLINE, width=4, joint="curve")
        if highlight_pts:
            draw.polygon(highlight_pts, fill=C_HIGHLIGHT)
            draw.line(poly_pts, fill=C_OUTLINE, width=4, joint="curve")

    # Define SSJ3 hair spikes fanning out around Freddy's head:
    # 1. MASSIVE TOP SPIKES (shooting up above the hat and forehead)
    # Center top mega spike (behind hat)
    draw_hair_spike(
        [(240, 220), (220, 80), (250, 25), (290, 85), (280, 220)],
        shadow_pts=[(250, 25), (290, 85), (280, 220), (265, 150)],
        highlight_pts=[(235, 100), (250, 35), (255, 90)]
    )
    
    # Top-Left mega spike (arching leftwards)
    draw_hair_spike(
        [(190, 230), (160, 110), (170, 30), (230, 100), (220, 220)],
        shadow_pts=[(190, 230), (160, 110), (170, 30), (185, 100)],
        highlight_pts=[(180, 50), (220, 110), (200, 130)]
    )
    
    # Far Top-Left spike
    draw_hair_spike(
        [(140, 250), (100, 140), (105, 55), (180, 120), (170, 230)],
        shadow_pts=[(140, 250), (100, 140), (105, 55), (125, 130)],
        highlight_pts=[(115, 75), (165, 125), (145, 150)]
    )

    # Top-Right mega spike (arching rightwards)
    draw_hair_spike(
        [(290, 220), (320, 95), (345, 35), (310, 130), (275, 230)],
        shadow_pts=[(345, 35), (310, 130), (275, 230), (300, 170)],
        highlight_pts=[(315, 105), (340, 45), (330, 115)]
    )
    
    # Far Top-Right spike
    draw_hair_spike(
        [(330, 240), (390, 130), (415, 65), (340, 150), (300, 230)],
        shadow_pts=[(415, 65), (340, 150), (300, 230), (350, 180)],
        highlight_pts=[(385, 140), (405, 75), (380, 110)]
    )

    # 2. FLANKING SIDE MANE SPIKES (cascading down left and right past ears)
    # Left side upper spike (outside left ear)
    draw_hair_spike(
        [(130, 270), (60, 190), (45, 120), (130, 180)],
        shadow_pts=[(130, 270), (60, 190), (45, 120), (75, 180)],
        highlight_pts=[(55, 135), (110, 180), (85, 185)]
    )
    
    # Left side mid spike
    draw_hair_spike(
        [(120, 320), (40, 260), (20, 200), (100, 230)],
        shadow_pts=[(120, 320), (40, 260), (20, 200), (50, 250)],
        highlight_pts=[(30, 215), (85, 235), (60, 250)]
    )
    
    # Left side lower spike (long cascading SSJ3 mane)
    draw_hair_spike(
        [(140, 390), (65, 360), (35, 300), (110, 310)],
        shadow_pts=[(140, 390), (65, 360), (35, 300), (65, 330)],
        highlight_pts=[(45, 315), (95, 320), (75, 345)]
    )
    
    # Left bottom-most flowing spike
    draw_hair_spike(
        [(170, 450), (95, 435), (70, 390), (135, 375)],
        shadow_pts=[(170, 450), (95, 435), (70, 390), (95, 410)],
        highlight_pts=[(80, 400), (120, 385), (105, 415)]
    )

    # Right side upper spike (outside right ear)
    draw_hair_spike(
        [(370, 260), (440, 185), (465, 115), (365, 190)],
        shadow_pts=[(465, 115), (440, 185), (370, 260), (410, 210)],
        highlight_pts=[(455, 130), (395, 190), (420, 180)]
    )
    
    # Right side mid spike
    draw_hair_spike(
        [(380, 320), (460, 255), (485, 190), (390, 235)],
        shadow_pts=[(485, 190), (460, 255), (380, 320), (430, 270)],
        highlight_pts=[(475, 205), (415, 240), (445, 235)]
    )
    
    # Right side lower spike
    draw_hair_spike(
        [(370, 390), (445, 355), (475, 295), (385, 305)],
        shadow_pts=[(475, 295), (445, 355), (370, 390), (420, 340)],
        highlight_pts=[(465, 310), (405, 315), (435, 330)]
    )
    
    # Right bottom-most flowing spike
    draw_hair_spike(
        [(340, 450), (415, 435), (440, 390), (365, 375)],
        shadow_pts=[(440, 390), (415, 435), (340, 450), (390, 415)],
        highlight_pts=[(430, 400), (385, 385), (405, 415)]
    )

    # 3. BACKGROUND HAIR BOTTOM MANE (behind chin/shoulders)
    draw_hair_spike(
        [(210, 470), (160, 480), (180, 420), (240, 420)],
        shadow_pts=[(210, 470), (160, 480), (180, 420)]
    )
    draw_hair_spike(
        [(260, 490), (230, 500), (220, 430), (280, 430)],
        shadow_pts=[(260, 490), (230, 500), (220, 430)]
    )
    draw_hair_spike(
        [(310, 470), (350, 480), (330, 420), (270, 420)],
        shadow_pts=[(310, 470), (350, 480), (330, 420)]
    )

    # 4. GOLDEN AURA GLOW (behind hair)
    aura_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    aura_draw = ImageDraw.Draw(aura_layer)
    # Draw soft golden aura blob following hair silhouette
    aura_draw.ellipse([50, 30, 460, 480], fill=(255, 220, 50, 65))
    aura_draw.ellipse([80, 50, 430, 450], fill=(255, 240, 100, 80))
    aura_layer = aura_layer.filter(ImageFilter.GaussianBlur(25))

    # Composite aura into canvas
    canvas.alpha_composite(aura_layer)
    
    # Composite background hair mane
    canvas.alpha_composite(hair_canvas)
    
    # Composite Freddy's Head cutout
    canvas.alpha_composite(head_scaled, (head_x, head_y))

    # 5. FOREGROUND SSJ3 FRONT BANG (The signature SSJ3 lock falling in front of the forehead!)
    front_bang = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fb_draw = ImageDraw.Draw(front_bang)
    
    # Front bang starts from above forehead (between eyes and hat) and points sharply down over the brow
    bang_pts = [
        (head_x + 90, head_y + 40),
        (head_x + 85, head_y + 85),
        (head_x + 105, head_y + 115),  # sharp tip hanging near left eye
        (head_x + 110, head_y + 80),
        (head_x + 118, head_y + 45),
    ]
    fb_draw.polygon(bang_pts, fill=C_BASE_GOLD, outline=C_OUTLINE, width=4)
    # Bang shadow on right edge
    fb_draw.polygon([
        (head_x + 105, head_y + 115),
        (head_x + 110, head_y + 80),
        (head_x + 118, head_y + 45),
        (head_x + 102, head_y + 75)
    ], fill=C_SHADOW_GOLD)
    # Bang highlight on left edge
    fb_draw.polygon([
        (head_x + 90, head_y + 45),
        (head_x + 87, head_y + 85),
        (head_x + 100, head_y + 105),
        (head_x + 97, head_y + 65)
    ], fill=C_HIGHLIGHT)
    fb_draw.line(bang_pts + [bang_pts[0]], fill=C_OUTLINE, width=4, joint="curve")

    # Secondary smaller front bang tuft
    bang2_pts = [
        (head_x + 118, head_y + 45),
        (head_x + 128, head_y + 90),   # tip
        (head_x + 135, head_y + 50)
    ]
    fb_draw.polygon(bang2_pts, fill=C_BASE_GOLD, outline=C_OUTLINE, width=3)
    fb_draw.line(bang2_pts + [bang2_pts[0]], fill=C_OUTLINE, width=3, joint="curve")

    canvas.alpha_composite(front_bang)

    # 6. BIO-ELECTRIC LIGHTNING SPARKS (SSJ2/SSJ3 crackling bolts)
    spark_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    s_draw = ImageDraw.Draw(spark_layer)
    
    bolts = [
        # Left upper bolt
        [(95, 120), (115, 135), (100, 160), (125, 175)],
        # Right upper bolt
        [(410, 140), (385, 160), (405, 185), (370, 205)],
        # Top-right bolt
        [(320, 60), (335, 80), (315, 95), (340, 115)],
        # Left lower bolt
        [(60, 280), (85, 295), (65, 320), (95, 335)],
        # Right lower bolt
        [(435, 270), (410, 290), (430, 315), (405, 335)],
        # Head foreground bolt (near cheek)
        [(head_x + 40, head_y + 110), (head_x + 55, head_y + 125), (head_x + 45, head_y + 145)],
    ]
    
    for bolt in bolts:
        # Glow cyan
        s_draw.line(bolt, fill=C_SPARK_CYAN, width=5, joint="curve")
        # Core white
        s_draw.line(bolt, fill=C_SPARK_CORE, width=2, joint="curve")
        # End nodes
        for pt in [bolt[0], bolt[-1]]:
            s_draw.ellipse([pt[0]-3, pt[1]-3, pt[0]+3, pt[1]+3], fill=C_SPARK_CORE)

    canvas.alpha_composite(spark_layer)

    # Save outputs:
    # 1. High res 512x512 preview in artifacts
    art_path = r"C:\Users\Ram_102Gb\.gemini\antigravity\brain\44197bcc-bae2-4262-954c-19b11d5da622\freddy_ssj3_logo_preview.png"
    canvas.save(art_path)
    print("Saved preview to:", art_path)

    # 2. Resized 256x256 game logo for assets/logos/logo_freddy.png
    game_logo = canvas.resize((256, 256), Image.Resampling.LANCZOS)
    game_path = r"assets\logos\logo_freddy.png"
    game_logo.save(game_path)
    print("Saved game logo to:", game_path)

if __name__ == "__main__":
    create_freddy_ssj3_logo()
