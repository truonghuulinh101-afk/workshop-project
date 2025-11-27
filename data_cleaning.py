import pandas as pd
import json

# 加载上传的 CSV 文件
file_path = '03movies.csv'  # 请替换为你自己的 CSV 文件路径
df = pd.read_csv(file_path)

# 查看数据的前几行
print(df.head())

# 1. 检查缺失值
print("\n缺失值统计：")
print(df.isnull().sum())

# 2. 处理异常值（过滤掉预算和收入为0或负数的行）
df = df[df['budget'] > 0]  # 去除预算为0或负数的行
df = df[df['revenue'] > 0]  # 去除收入为0或负数的行

# 3. 格式化数据（将 release_date 列转换为日期格式）
df['release_date'] = pd.to_datetime(df['release_date'])

# 4. 提取有用的列（解析 genres 列中的 JSON 数据）
df['genres'] = df['genres'].apply(lambda x: [genre['name'] for genre in json.loads(x)] if pd.notnull(x) else [])

# 5. 删除不必要的列
df.drop(columns=['homepage', 'overview', 'status', 'tagline'], inplace=True)

# 6. 重命名列名
df.rename(columns={
    'budget': 'Budget',
    'genres': 'Genres',
    'release_date': 'Release Date',
    'revenue': 'Revenue',
    'vote_average': 'Average Vote',
    'vote_count': 'Vote Count'
}, inplace=True)

# 查看清洗后的数据
print("\n清洗后的数据：")
print(df.head())

# 导出清洗后的数据
df.to_csv(r'C:/Users/朱子晗/Desktop/Documents/cleaned_movies.csv', index=False)


