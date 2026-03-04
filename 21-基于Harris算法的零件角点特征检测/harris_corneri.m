function harris_corner_gui()
    % 创建UI窗口
    fig = uifigure('Position', [100, 100, 800, 600], 'Name', 'Harris角点检测');
    
    % 创建按钮和文本框
    loadBtn = uibutton(fig, 'Text', '加载图像', 'Position', [50, 550, 100, 30]);
    processBtn = uibutton(fig, 'Text', '处理图像', 'Position', [600, 550, 100, 30]);
 
    
    % 创建显示区域
    ax1 = axes(fig, 'Position', [0.3, 0.3, 0.4, 0.5]);
    
    
    % 初始化图像路径和参数
    imgPath = '';  % 存储图像路径
    ori_im = [];
    result = [];
    
    % 按钮回调函数：加载图像
    loadBtn.ButtonPushedFcn = @(btn, event) loadImage(ax1);
    
    % 按钮回调函数：处理图像
    processBtn.ButtonPushedFcn = @(btn, event) processImage();
    

    function loadImage(ax1)
        % 选择并加载图像
        [file, path] = uigetfile({'*.png; *.jpg; *.jpeg; *.bmp', '所有图像文件'}, '选择图像文件');
        if file
            imgPath = fullfile(path, file);  % 保存图像路径
            X = imread(imgPath);  % 读取图像

            % 获取图像的相关信息
            Info = imfinfo(imgPath); 
            if (Info.BitDepth > 8)
                % 如果图像为彩色图像，转换为灰度图像
                ori_im = rgb2gray(X);
            else
                ori_im = X; % 如果是灰度图像，直接使用
            end

            % 显示原始图像
            imshow(ori_im, 'Parent', ax1);
            title(ax1, '原始图像');
        end
    end

    function processImage(ax2, k, resultLabel)
X = imread(imgPath ); % 读取图像

% 获取图像的相关信息
Info = imfinfo(imgPath); 
if (Info.BitDepth > 8)
    % 如果图像为彩色图像，转换为灰度图像
    f = rgb2gray(X);
else
    f = X; % 如果是灰度图像，直接使用
end

% 计算图像亮度f(x,y)在点(x,y)处的梯度-----------------------------------
ori_im = double(f) / 255; % 将图像数据归一化至[0, 1]
fx = [-2 -1 0 1 2]; % x方向梯度算子
Ix = filter2(fx, ori_im); % x方向梯度

fy = [-2; -1; 0; 1; 2]; % y方向梯度算子
Iy = filter2(fy, ori_im); % y方向梯度

% 构造自相关矩阵----------------------------------------------
Ix2 = Ix .^ 2; % x方向梯度的平方
Iy2 = Iy .^ 2; % y方向梯度的平方
Ixy = Ix .* Iy; % x与y方向的梯度乘积

clear Ix;
clear Iy;

% 使用高斯窗函数进行平滑
h = fspecial('gaussian', [7 7], 2); % 产生7x7的高斯窗函数，标准差为2

Ix2 = filter2(h, Ix2); % 对Ix^2进行高斯滤波
Iy2 = filter2(h, Iy2); % 对Iy^2进行高斯滤波
Ixy = filter2(h, Ixy); % 对Ixy进行高斯滤波

% 提取特征点-----------------------------------------------------
height = size(ori_im, 1);
width = size(ori_im, 2);
result = zeros(height, width); % 纪录角点位置，角点处值为1

R = zeros(height, width);
Rmax = 0; % 图像中最大的R值
k = 0.06; % 常数k

% 计算每个点的角点响应值R
for i = 1:height
    for j = 1:width
        M = [Ix2(i, j), Ixy(i, j); Ixy(i, j), Iy2(i, j)];
        R(i, j) = det(M) - k * (trace(M))^2; % 计算响应值R
        if R(i, j) > Rmax
            Rmax = R(i, j); % 更新最大的R值
        end
    end
end

% 设定阈值T，R(i, j) > T时判定为候选角点
T = 0.01 * Rmax;

% 进行局部非极大值抑制---------------------------------------
cnt = 0;
for i = 2:height-1
    for j = 2:width-1
        if (R(i, j) > T && R(i, j) > R(i-1, j-1) && R(i, j) > R(i-1, j) && R(i, j) > R(i-1, j+1) && ...
                R(i, j) > R(i, j-1) && R(i, j) > R(i, j+1) && R(i, j) > R(i+1, j-1) && ...
                R(i, j) > R(i+1, j) && R(i, j) > R(i+1, j+1))
            result(i, j) = 1; % 记录角点位置
            cnt = cnt + 1;
        end
    end
end

% 提取角点位置
i = 1;
for j = 1:height
    for k = 1:width
        if result(j, k) == 1
            corners1(i, 1) = j;
            corners1(i, 2) = k;
            i = i + 1;
        end
    end
end

[posc, posr] = find(result == 1); % 找到所有角点的位置

% 显示结果
figure, imshow(ori_im);
hold on;
plot(posr, posc, 'r+', 'MarkerSize', 5); % 在角点位置绘制红色十字标记
title('Harris 角点检测');
end
end
