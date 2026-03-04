classdef StereoVisionApp < matlab.apps.AppBase
 
    % 与应用程序组件相对应的属性
    properties (Access = public)
        UIFigure             matlab.ui.Figure % MATLAB 图形界面
        LeftImageAxes        matlab.ui.control.UIAxes % 左图像坐标轴
        RightImageAxes       matlab.ui.control.UIAxes % 右图像坐标轴
        LoadLeftButton       matlab.ui.control.Button % 加载左图像按钮
        LoadRightButton      matlab.ui.control.Button % 加载右图像按钮
        LocatePartsButton    matlab.ui.control.Button % 零件定位按钮
    end
    
    properties (Access = private)
    LeftImage            % 存储左图像
    RightImage           % 存储右图像
    LeftImagePaths        % 存储左图像路径
    RightImagePaths       % 存储右图像路径
    end
 
    % 应用程序启动函数
    methods (Access = private)
 
        % 组件创建后执行的代码
        function startupFcn(app)
            % (可以在这里添加任何初始化代码)
        end
    end
 
    % 应用程序回调
    methods (Access = private)
 
            function LoadLeftButtonPushed(app, event)
                % 进行零件定位时，左图像至少选择2张以上
                [files, path] = uigetfile({'*.jpg;*.png;*.bmp', '图像文件 (*.jpg, *.png, *.bmp)'}, ...
                    'MultiSelect', 'on');
                if isequal(files, 0)
                    disp('用户选择了取消');
                else
                    app.LeftImagePaths = fullfile(path, files); % 存储所有左图像路径
                    % 可以在这里预加载其中一张左图像
                    app.LeftImage = imread(app.LeftImagePaths{1});
                    imshow(app.LeftImage, 'Parent', app.LeftImageAxes);
                end
            end
     
            function LoadRightButtonPushed(app, event)
                %进行零件定位时，右图像至少选择2张以上
                [files, path] = uigetfile({'*.jpg;*.png;*.bmp', '图像文件 (*.jpg, *.png, *.bmp)'}, ...
                    'MultiSelect', 'on');
                if isequal(files, 0)
                    disp('用户选择了取消');
                else
                    app.RightImagePaths = fullfile(path, files); % 存储所有右图像路径
                    % 可以在这里预加载其中一张右图像
                    app.RightImage = imread(app.RightImagePaths{1});
                    imshow(app.RightImage, 'Parent', app.RightImageAxes);
                end
            end
     
        % 零件定位按钮的回调函数
        function LocatePartsButtonPushed(app, event)
            if isempty(app.LeftImagePaths) || isempty(app.RightImagePaths)
                uialert(app.UIFigure, '请先导入左右图像！', '警告');
                return;
            end
            % 在图像中检测标定图案
                detector = vision.calibration.stereo.CheckerboardDetector();
                [imagePoints, imagesUsed] = detectPatternPoints(detector, app.LeftImagePaths, app.RightImagePaths);
                
                % 为平面图案的关键点生成世界坐标
                squareSize = 3;  % 单位为'毫米'
                worldPoints = generateWorldPoints(detector, 'SquareSize', squareSize);
                
                % 从第一组立体对中读取一张图像
                I1 = imread(app.LeftImagePaths{1});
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
                I2 = imread(app.RightImagePaths{1});
                [J1, J2, reprojectionMatrix] = rectifyStereoImages(I1, I2, stereoParams);
                
                for i = 1:size(imagePoints, 3)  % size(imagePoints, 3) 是图像对的数量
                    % 读取当前图像对的左图和右图
                    I1 = imread(app.LeftImagePaths{i});  % 左图
                    I2 = imread(app.RightImagePaths{i});  % 右图
                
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
            
            % 假设你已经有了定位结果，可以在这里显示或保存结果
            uialert(app.UIFigure, '零件定位完成！', '成功');
        end
    end
 
    % 组件初始化
    methods (Access = private)
 
        % 创建UIFigure和组件
        function createComponents(app)
 
            % 创建UIFigure并在所有组件创建之前隐藏
            app.UIFigure = uifigure('Visible', 'off');
 
            % 创建LeftImageAxes
            app.LeftImageAxes = uiaxes(app.UIFigure);
            title(app.LeftImageAxes, '左图像') % 设置标题为“左图像”
            app.LeftImageAxes.Position = [51 151 240 240]; % 设置位置
 
            % 创建RightImageAxes
            app.RightImageAxes = uiaxes(app.UIFigure);
            title(app.RightImageAxes, '右图像') % 设置标题为“右图像”
            app.RightImageAxes.Position = [300 151 240 240]; % 设置位置
 
            % 创建LoadLeftButton
            app.LoadLeftButton = uibutton(app.UIFigure, 'push');
            app.LoadLeftButton.ButtonPushedFcn = createCallbackFcn(app, @LoadLeftButtonPushed, true);
            app.LoadLeftButton.Position = [51 51 100 22]; % 设置位置
            app.LoadLeftButton.Text = '导入左图像'; % 设置按钮文本
 
            % 创建LoadRightButton
            app.LoadRightButton = uibutton(app.UIFigure, 'push');
            app.LoadRightButton.ButtonPushedFcn = createCallbackFcn(app, @LoadRightButtonPushed, true);
            app.LoadRightButton.Position = [202 51 100 22]; % 设置位置
            app.LoadRightButton.Text = '导入右图像'; % 设置按钮文本
 
            % 创建LocatePartsButton
            app.LocatePartsButton = uibutton(app.UIFigure, 'push');
            app.LocatePartsButton.ButtonPushedFcn = createCallbackFcn(app, @LocatePartsButtonPushed, true);
            app.LocatePartsButton.Position = [341 51 131 22]; % 设置位置
            app.LocatePartsButton.Text = '零件定位'; % 设置按钮文本
 
            % 在所有组件创建后显示图形界面
            app.UIFigure.Visible = 'on';
        end
    end
 
    % 应用程序构造函数
    methods (Access = public)
 
        % 构造应用程序
        function app = StereoVisionApp
 
            % 创建并配置组件
            createComponents(app)
 
            % 执行启动函数
            startupFcn(app)
        end
    end
end