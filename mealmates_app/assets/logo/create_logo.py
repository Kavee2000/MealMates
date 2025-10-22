#!/usr/bin/env python3
"""
MealMates App Logo Generator
Creates a high-resolution PNG logo with fork and knife design in green theme
"""

from PIL import Image, ImageDraw
import os

def create_app_logo():
    # Create a 1024x1024 image with transparent background
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Colors (green theme)
    primary_green = (76, 175, 80)  # #4CAF50
    dark_green = (46, 125, 50)     # #2E7D32
    light_green = (102, 187, 106)  # #66BB6A
    
    # Draw background circle
    margin = 50
    draw.ellipse([margin, margin, size-margin, size-margin], 
                 fill=primary_green, outline=dark_green, width=8)
    
    # Draw inner circle
    inner_margin = 100
    draw.ellipse([inner_margin, inner_margin, size-inner_margin, size-inner_margin], 
                 fill=light_green)
    
    # Draw fork
    fork_center_x = size // 2 - 150
    fork_center_y = size // 2
    
    # Fork handle
    handle_width = 20
    draw.rectangle([fork_center_x - handle_width//2, fork_center_y - 60, 
                   fork_center_x + handle_width//2, fork_center_y + 60], 
                   fill=dark_green)
    
    # Fork prongs
    prong_width = 8
    prong_height = 40
    prong_spacing = 20
    
    for i in range(3):
        x = fork_center_x - prong_spacing + (i * prong_spacing)
        draw.rectangle([x - prong_width//2, fork_center_y - 80, 
                       x + prong_width//2, fork_center_y - 80 + prong_height], 
                       fill=dark_green)
    
    # Fork base
    base_width = 60
    base_height = 15
    draw.rectangle([fork_center_x - base_width//2, fork_center_y - 20, 
                   fork_center_x + base_width//2, fork_center_y - 20 + base_height], 
                   fill=dark_green)
    
    # Draw knife
    knife_center_x = size // 2 + 150
    knife_center_y = size // 2
    
    # Knife handle
    draw.rectangle([knife_center_x - handle_width//2, knife_center_y - 60, 
                   knife_center_x + handle_width//2, knife_center_y + 60], 
                   fill=dark_green)
    
    # Knife blade
    blade_width = 80
    blade_height = 40
    draw.rectangle([knife_center_x - blade_width, knife_center_y - blade_height//2, 
                   knife_center_x + 20, knife_center_y + blade_height//2], 
                   fill=dark_green)
    
    # Knife blade edge (darker)
    draw.polygon([(knife_center_x - blade_width, knife_center_y - blade_height//2),
                  (knife_center_x - 20, knife_center_y - 10),
                  (knife_center_x + 20, knife_center_y - 10),
                  (knife_center_x + 20, knife_center_y - blade_height//2)], 
                 fill=primary_green)
    
    # Draw decorative circles
    for radius in [400, 350]:
        draw.ellipse([size//2 - radius, size//2 - radius, size//2 + radius, size//2 + radius], 
                     outline=light_green, width=2)
    
    # Save the image
    output_path = 'app_logo.png'
    img.save(output_path, 'PNG')
    print(f"✅ Logo created successfully: {output_path}")
    print(f"📏 Size: {size}x{size} pixels")
    
    return output_path

if __name__ == "__main__":
    # Ensure the assets/logo directory exists
    os.makedirs('assets/logo', exist_ok=True)
    
    # Change to the assets/logo directory
    os.chdir('assets/logo')
    
    # Create the logo
    create_app_logo()
