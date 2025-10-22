#!/usr/bin/env python3
"""
Generate MealMates App Icon
Creates a modern app icon based on the provided design description:
- Green heart with white spoon and fork crossed inside
- Orange hand at the bottom supporting the elements
- Clean, modern, minimalist style
"""

from PIL import Image, ImageDraw, ImageFilter
import os
import math

def create_mealmates_icon(size=1024):
    """Create the MealMates app icon at the specified size"""
    
    # Create a transparent background
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Calculate dimensions based on size
    center_x, center_y = size // 2, size // 2
    heart_radius = int(size * 0.35)
    hand_radius = int(size * 0.25)
    
    # Colors
    heart_green = (46, 125, 50)  # Material Green 800
    heart_green_dark = (27, 94, 32)  # Material Green 900
    white = (255, 255, 255, 255)
    orange = (255, 152, 0)  # Material Orange 500
    orange_dark = (245, 124, 0)  # Material Orange 600
    
    # Draw the orange hand at the bottom
    hand_center_y = center_y + int(heart_radius * 0.3)
    hand_rect = [
        center_x - hand_radius,
        hand_center_y - hand_radius // 2,
        center_x + hand_radius,
        hand_center_y + hand_radius // 2
    ]
    
    # Create hand with rounded rectangle
    hand_img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    hand_draw = ImageDraw.Draw(hand_img)
    hand_draw.rounded_rectangle(hand_rect, radius=hand_radius//2, fill=orange)
    
    # Add shadow to hand
    hand_shadow = hand_img.filter(ImageFilter.GaussianBlur(radius=size//64))
    img.paste(hand_shadow, (0, 0), hand_shadow)
    img.paste(hand_img, (0, 0), hand_img)
    
    # Draw the heart
    heart_points = []
    heart_width = heart_radius * 2
    heart_height = int(heart_radius * 1.8)
    
    # Create heart shape using mathematical formula
    for angle in range(0, 360, 2):
        rad = math.radians(angle)
        # Heart equation: r = a(1 + cos(θ))
        r = heart_radius * (1 + math.cos(rad)) * 0.5
        x = center_x + r * math.cos(rad)
        y = center_y - r * math.sin(rad) * 0.7 - heart_radius * 0.1
        heart_points.append((x, y))
    
    # Draw heart with gradient effect
    heart_img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    heart_draw = ImageDraw.Draw(heart_img)
    
    if heart_points:
        heart_draw.polygon(heart_points, fill=heart_green)
        
        # Add gradient effect by drawing a slightly smaller heart
        heart_points_inner = []
        for angle in range(0, 360, 2):
            rad = math.radians(angle)
            r = (heart_radius * 0.9) * (1 + math.cos(rad)) * 0.5
            x = center_x + r * math.cos(rad)
            y = center_y - r * math.sin(rad) * 0.7 - heart_radius * 0.1
            heart_points_inner.append((x, y))
        
        if heart_points_inner:
            heart_draw.polygon(heart_points_inner, fill=heart_green_dark)
    
    # Add shadow to heart
    heart_shadow = heart_img.filter(ImageFilter.GaussianBlur(radius=size//32))
    img.paste(heart_shadow, (0, 0), heart_shadow)
    img.paste(heart_img, (0, 0), heart_img)
    
    # Draw the spoon and fork
    cutlery_size = int(heart_radius * 0.6)
    cutlery_x = center_x
    cutlery_y = center_y - heart_radius * 0.1
    
    # Spoon
    spoon_width = cutlery_size // 8
    spoon_length = cutlery_size
    spoon_rect = [
        cutlery_x - spoon_width // 2,
        cutlery_y - spoon_length // 2,
        cutlery_x + spoon_width // 2,
        cutlery_y + spoon_length // 2
    ]
    draw.rounded_rectangle(spoon_rect, radius=spoon_width//4, fill=white)
    
    # Spoon bowl
    spoon_bowl_size = int(spoon_width * 1.5)
    spoon_bowl_rect = [
        cutlery_x - spoon_bowl_size // 2,
        cutlery_y - spoon_length // 2 - spoon_bowl_size // 2,
        cutlery_x + spoon_bowl_size // 2,
        cutlery_y - spoon_length // 2 + spoon_bowl_size // 2
    ]
    draw.ellipse(spoon_bowl_rect, fill=white)
    
    # Fork
    fork_width = cutlery_size // 8
    fork_length = cutlery_size
    fork_rect = [
        cutlery_x - fork_width // 2,
        cutlery_y - fork_length // 2,
        cutlery_x + fork_width // 2,
        cutlery_y + fork_length // 2
    ]
    draw.rounded_rectangle(fork_rect, radius=fork_width//4, fill=white)
    
    # Fork tines
    tine_width = fork_width // 3
    tine_length = int(fork_length * 0.3)
    for i in range(3):
        tine_x = cutlery_x - fork_width // 2 + (i + 1) * fork_width // 4
        tine_rect = [
            tine_x - tine_width // 2,
            cutlery_y - fork_length // 2,
            tine_x + tine_width // 2,
            cutlery_y - fork_length // 2 + tine_length
        ]
        draw.rounded_rectangle(tine_rect, radius=tine_width//4, fill=white)
    
    return img

def generate_all_sizes():
    """Generate app icons in all required sizes"""
    
    # Android icon sizes
    android_sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192,
    }
    
    # iOS icon sizes
    ios_sizes = {
        'ios_20': 20,
        'ios_29': 29,
        'ios_40': 40,
        'ios_58': 58,
        'ios_60': 60,
        'ios_76': 76,
        'ios_80': 80,
        'ios_87': 87,
        'ios_114': 114,
        'ios_120': 120,
        'ios_152': 152,
        'ios_167': 167,
        'ios_180': 180,
        'ios_1024': 1024,
    }
    
    # Create output directory
    output_dir = 'generated_icons'
    os.makedirs(output_dir, exist_ok=True)
    
    print("Generating MealMates app icons...")
    
    # Generate Android icons
    android_dir = os.path.join(output_dir, 'android')
    os.makedirs(android_dir, exist_ok=True)
    
    for folder, size in android_sizes.items():
        folder_path = os.path.join(android_dir, folder)
        os.makedirs(folder_path, exist_ok=True)
        
        icon = create_mealmates_icon(size)
        icon.save(os.path.join(folder_path, 'ic_launcher.png'))
        icon.save(os.path.join(folder_path, 'launcher_icon.png'))
        print(f"Generated {folder}/ic_launcher.png ({size}x{size})")
    
    # Generate iOS icons
    ios_dir = os.path.join(output_dir, 'ios')
    os.makedirs(ios_dir, exist_ok=True)
    
    for name, size in ios_sizes.items():
        icon = create_mealmates_icon(size)
        icon.save(os.path.join(ios_dir, f'{name}.png'))
        print(f"Generated iOS {name}.png ({size}x{size})")
    
    # Generate web icon
    web_icon = create_mealmates_icon(512)
    web_icon.save(os.path.join(output_dir, 'web_icon.png'))
    print("Generated web_icon.png (512x512)")
    
    print(f"\nAll icons generated in '{output_dir}' directory!")
    print("Copy the Android icons to android/app/src/main/res/")
    print("Copy the iOS icons to ios/Runner/Assets.xcassets/AppIcon.appiconset/")
    print("Copy web_icon.png to web/")

if __name__ == "__main__":
    generate_all_sizes()
