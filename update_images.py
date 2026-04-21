import re
import urllib.parse

file_path = r'd:\AppDevelopment\CP\gympal\lib\features\diet\data\datasources\mock_food_database.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

def replace_image_url(match):
    name = match.group(1)
    calories = match.group(2)
    protein = match.group(3)
    carbs = match.group(4)
    fats = match.group(5)
    
    # URL encode the name and add ' food plate photography' for better image generation by Pollinations AI
    encoded_name = urllib.parse.quote(f"delicious {name} food plate isolated")
    
    new_url = f"https://image.pollinations.ai/prompt/{encoded_name}?width=200&height=200&nologo=true"
    
    return f"name: '{name}', calories: {calories}, protein: {protein}, carbs: {carbs}, fats: {fats}, imageUrl: '{new_url}'"

# Use regex to match all components up to the imageUrl field.
pattern = r"name:\s*'([^']+)',\s*calories:\s*(\d+),\s*protein:\s*(\d+),\s*carbs:\s*(\d+),\s*fats:\s*(\d+),\s*imageUrl:\s*'[^']+'"

new_content = re.sub(pattern, replace_image_url, content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(new_content)

print(f"Successfully updated image URLs using regex!")
