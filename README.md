
# Introduction
搭建《深入linux内核架构》实验环境，学习用

# Env
- docker: ubuntu14.04，主要用于编译
- linux: 2.6.26
- busybox: 1.30.1

# 构建compile_commands.json
1. docker中执行`apt install bear`
2. `bear make -C linux-2.6.26 bzImage`
3. 替换compile_commands.json中的文件路径
4. vscode重启clangd，建立索引caches