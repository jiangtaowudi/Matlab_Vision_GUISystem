% 定义要处理的图像
imageFileNames1 = {'C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\数据集\left01.jpg',...
                   'C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\数据集\left02.jpg',...
                   
                   }
imageFileNames2 = {'C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\数据集\right01.jpg',...
                   'C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\数据集\right02.jpg',...
                   
                   }

% 在图像中检测标定图案
detector = vision.calibration.stereo.CheckerboardDetector();
[imagePoints, imagesUsed] = detectPatternPoints(detector, imageFileNames1, imageFileNames2);

% 为平面图案的关键点生成世界坐标
squareSize = 3;  % 单位为'毫米'
worldPoints = generateWorldPoints(detector, 'SquareSize', squareSize);

% 从第一组立体对中读取一张图像
I1 = imread(imageFileNames1{1});
[mrows, ncols, ~] = size(I1);

% 标定相机
[stereoParams, pairsUsed, estimationErrors] = estimateCameraParameters(imagePoints, worldPoints, ...
    'EstimateSkew', true, 'EstimateTangentialDistortion', true, ...
    'NumRadialDistortionCoefficients', 3, 'WorldUnits', 'millimeters', ...
    'InitialIntrinsicMatrix', [], 'InitialRadialDistortion', [], ...
    'ImageSize', [mrows, ncols]);

% 查看重投影误差
h1=figure; showReprojectionErrors(stereoParams);

% 可视化图案位置
h2=figure; showExtrinsics(stereoParams, 'CameraCentric');

% 显示参数估计误差
displayErrors(estimationErrors, stereoParams);

% 可以使用标定数据来校正立体图像
I2 = imread(imageFileNames2{1});
[J1, J2, reprojectionMatrix] = rectifyStereoImages(I1, I2, stereoParams);

for i = 1:size(imagePoints, 3)  % size(imagePoints, 3) 是图像对的数量
    % 读取当前图像对的左图和右图
    I1 = imread(imageFileNames1{i});  % 左图
    I2 = imread(imageFileNames2{i});  % 右图

    % 获取当前图像对的 2D 特征点
    imagePointsLeft = imagePoints(:,:,i,1);  % 左图点
    imagePointsRight = imagePoints(:,:,i,2); % 右图点

    % 使用三角测量方法计算 3D 点
    [reconstructedPoints, reprojectionError] = triangulate(imagePointsLeft, imagePointsRight, stereoParams);

    % 确保坐标系统一，将右相机点转换到左相机坐标系
    R = stereoParams.RotationOfCamera2;      % 右相机相对于左相机的旋转矩阵
    T = stereoParams.TranslationOfCamera2;  % 右相机相对于左相机的平移向量
    reconstructedPointsRightInLeft = (R * reconstructedPoints')' + T;

    % 保存重建点的结果
    % 保存左相机坐标系下的重建点
    outputTextFileNameLeft = fullfile('C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\left', ['reconstructedPoints_left_pair_' num2str(i) '.txt']);
    if ~exist('D:\matlab_out\left', 'dir')
        mkdir('D:\matlab_out\left');
    end
    fileID = fopen(outputTextFileNameLeft, 'w');
    fprintf(fileID, '点ID, X, Y, Z\n');
    for j = 1:size(reconstructedPoints, 1)
        fprintf(fileID, '%d, %.2f, %.2f, %.2f\n', j, reconstructedPoints(j, 1), reconstructedPoints(j, 2), reconstructedPoints(j, 3));
    end
    fclose(fileID);

    % 保存右相机重建点（已转换到左相机坐标系）
    outputTextFileNameRightInLeft = fullfile('C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\right', ['reconstructedPoints_right_in_left_pair_' num2str(i) '.txt']);
    if ~exist('D:\matlab_out\right', 'dir')
        mkdir('D:\matlab_out\right');
    end
    fileID = fopen(outputTextFileNameRightInLeft, 'w');
    fprintf(fileID, '点ID, X, Y, Z\n');
    for j = 1:size(reconstructedPointsRightInLeft, 1)
        fprintf(fileID, '%d, %.2f, %.2f, %.2f\n', j, reconstructedPointsRightInLeft(j, 1), reconstructedPointsRightInLeft(j, 2), reconstructedPointsRightInLeft(j, 3));
    end
    fclose(fileID);

    % 在左图上绘制编号的点
    I1_with_points = I1;
    for j = 1:size(imagePointsLeft, 1)
        position = round(imagePointsLeft(j, :));
        I1_with_points = insertText(I1_with_points, position, num2str(j), 'TextColor', 'red', 'BoxColor', 'white', 'FontSize', 14);
    end

    % 保存带编号的左图图像
    outputImageNameLeft = fullfile('C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\left', ['numbered_points_left_pair_' num2str(i) '.jpg']);
    imwrite(I1_with_points, outputImageNameLeft);

    % 在右图上绘制编号的点
    I2_with_points = I2;
    for j = 1:size(imagePointsRight, 1)
        position = round(imagePointsRight(j, :));
        I2_with_points = insertText(I2_with_points, position, num2str(j), 'TextColor', 'blue', 'BoxColor', 'white', 'FontSize', 14);
    end

    % 保存带编号的右图图像
    outputImageNameRight = fullfile('C:\Users\jiang\Desktop\16-19章视觉材料整理\19-基于双目立体视觉的零件定位\right', ['numbered_points_right_pair_' num2str(i) '.jpg']);
    imwrite(I2_with_points, outputImageNameRight);
end
 
 
 
 
 