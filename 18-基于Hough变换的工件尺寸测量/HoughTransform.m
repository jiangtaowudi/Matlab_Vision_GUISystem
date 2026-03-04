clear;clc;close all;
[file, path] = uigetfile({'*.jpg;*.png;*.bmp;*.jpeg', '图像文件(*.jpg, *.png, *.bmp, *.jpeg)'});
fullFilePath = fullfile(path, file);
f = imread(fullFilePath);
figure;imshow(f);
f = rgb2gray(f);%转灰度
f = im2bw(f);%二值化
% figure;imshow(f);
f1 = bwmorph(f,'close',Inf);
f1 = bwmorph(f1,'thin',Inf);
% figure;imshow(f1);
[y1 x1]= find(f1 ==1);
d = sqrt((x1(1) - x1(end) )^2 + (y1(1) - y1(end) )^2 );%求解直线两端坐标像素距离
k = 10/d;%像素与实际尺寸换算系数
g = imread(fullFilePath);
% figure;imshow(g);
g = rgb2gray(g);%转灰度
g = im2bw(g);%二值化
% figure;imshow(g);
g1 = bwmorph(~g,'close',Inf);
% figure;imshow(g1);
g1 = bwmorph(g1,'remove',Inf);
figure;imshow(g1);
[centers1, radii1, metric1] = imfindcircles(g1,[5 20]);%利用Hough变换检测小圆
[centers2, radii2, metric2] = imfindcircles(g1,[60 100]);%利用Hough变换检测大圆
d1 = radii1*k*2;%小圆直径
fprintf('小圆直径,%d\n',d1)
d2 = radii2*k*2;%大圆直径
fprintf('大圆直径,%d\n',d2)
D = sqrt((centers1(1) - centers2(1) )^2 + (centers1(2) - centers2(2) )^2 )*k;%两圆圆心距
fprintf('圆心距,%d\n',D)
error_d1 = abs(d1 - 3.28)/3.28;%小圆直径误差
fprintf('小圆直径误差,%d\n' , error_d1);
error_d2 = abs(d2 - 26.43)/26.43;%大圆直径误差
fprintf('大圆直径误差,%d\n' , error_d2);
error_D = abs(D - 17.50)/17.50;%圆心距误差
fprintf('圆心距误差,%d\n' , error_D);
