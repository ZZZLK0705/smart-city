import json
import pandas as pd

# 读取 JSON 文件
with open('/Users/zzzlk/Desktop/city_geo_list_utf8.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# 解析为表格格式
city_list = []
for city, coords in data.items():
    city_list.append({
        'city': city,
        'longitude': coords['lng'],
        'latitude': coords['lat']
    })

df = pd.DataFrame(matches, columns=['city', 'longitude', 'latitude'])
df['longitude'] = df['longitude'].astype(float)
df['latitude'] = df['latitude'].astype(float)

# ✅ 在城市名后面加“市”
df['city'] = df['city'] + '市'
df = pd.DataFrame(city_list)

# 保存为 CSV（也可另存为 .dta）
df.to_csv('/Users/zzzlk/Desktop/city_geo_list_utf8.csv', index=False, encoding='utf-8-sig')
# 如果你想要保存为 Stata 格式：
# df.to_stata('city_coordinates.dta', write_index=False)

print("转换完成，保存为 city_coordinates.csv")
