classdef CameraCalibrationApp < matlab.apps.AppBase

    % 与应用程序组件对应的属性
    properties (Access = public)
        UIFigure                 matlab.ui.Figure
        LoadImageButton          matlab.ui.control.Button
        CalibrateButton          matlab.ui.control.Button
        CorrectDistortionButton  matlab.ui.control.Button
        SaveButton               matlab.ui.control.Button
        UIAxes                   matlab.ui.control.UIAxes
        UIAxesCorrected          matlab.ui.control.UIAxes
        StatusLamp               matlab.ui.control.Lamp
    end
    
    properties (Access = private)
        Image % 加载的图像
        CameraParams % 相机参数
    end

    % 处理组件事件的回调函数
    methods (Access = private)

        % 组件创建后执行的代码
        function startupFcn(app)
            app.Image = [];
            app.CameraParams = cameraParameters();
        end

        % 按钮按下函数：LoadImageButton
        function LoadImageButtonPushed(app, event)
            [file, path] = uigetfile({'*.jpg;*.png;*.bmp', '图像文件 (*.jpg, *.png, *.bmp)'});
            if isequal(file, 0)
                disp('用户选择了取消');
            else
                app.Image = imread(fullfile(path, file));
                imshow(app.Image, 'Parent', app.UIAxes);
                app.StatusLamp.Color = 'g'; % 表示图像加载成功
            end
        end

        % 按钮按下函数：CalibrateButton
        function CalibrateButtonPushed(app, event)
            % 这是实际校准过程的占位符
            % 在实际应用中，你会加载校准图像及其对应点
            % 并使用estimateCameraParameters来校准相机
            
            % 为了演示，我们将创建虚拟相机参数
            app.CameraParams = cameraParameters('IntrinsicMatrix', [1000, 0, 500; 0, 1000, 500; 0, 0, 1], ...
                                               'RadialDistortion', [0.1, -0.05], 'TangentialDistortion', [0.001, 0.001]);
            disp('相机校准完成。');
            app.StatusLamp.Color = 'b'; % 表示校准完成
        end

        % 按钮按下函数：CorrectDistortionButton
        function CorrectDistortionButtonPushed(app, event)
            if isempty(app.Image)
                disp('请先加载图像。');
                app.StatusLamp.Color = 'r'; % 表示出错
                return;
            end
            
            % 校正加载图像中的畸变
            correctedImage = undistortImage(app.Image, app.CameraParams);
            
            % 显示校正后的图像
            imshow(correctedImage, 'Parent', app.UIAxesCorrected);
            app.StatusLamp.Color = 'g'; % 表示校正完成
        end

        % 按钮按下函数：SaveButton
        function SaveButtonPushed(app, event)
            if isempty(app.Image) || isempty(app.CameraParams)
                disp('请先加载图像并校准相机。');
                app.StatusLamp.Color = 'r'; % 表示出错
                return;
            end
            
            % 保存相机参数和校正后的图像
            cameraParamsValue = app.CameraParams;
            save('cameraParams.mat', 'cameraParamsValue');
            %save('cameraParams.mat', 'app.CameraParams');
            imwrite(undistortImage(app.Image, app.CameraParams), 'corrected_image.jpg');
            disp('相机参数和校正后的图像已保存。');
            app.StatusLamp.Color = 'b'; % 表示保存完成
        end
    end

    % 组件初始化
    methods (Access = private)

        % 创建UIFigure和组件
        function createUIFigure(app)
            % 创建UIFigure并在所有组件创建之前隐藏
            app.UIFigure = uifigure('Visible', 'off');

            % 创建UIAxes
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, '原始图像');
            position = app.UIAxes.Position;
            app.UIAxes.Position = [position(1), position(2)+50, 200, 200];

            % 创建UIAxesCorrected
            app.UIAxesCorrected = uiaxes(app.UIFigure);
            title(app.UIAxesCorrected, '校正后的图像');
            position = app.UIAxesCorrected.Position;
            app.UIAxesCorrected.Position = [position(1)+310, position(2)+50, 200, 200];

            % 创建LoadImageButton
            app.LoadImageButton = uibutton(app.UIFigure, 'push');
            app.LoadImageButton.ButtonPushedFcn = createCallbackFcn(app, @LoadImageButtonPushed, true);
            app.LoadImageButton.Position = [20 20 100 22];
            app.LoadImageButton.Text = '加载图像';

            % 创建CalibrateButton
            app.CalibrateButton = uibutton(app.UIFigure, 'push');
            app.CalibrateButton.ButtonPushedFcn = createCallbackFcn(app, @CalibrateButtonPushed, true);
            app.CalibrateButton.Position = [140 20 100 22];
            app.CalibrateButton.Text = '校准';

            % 创建CorrectDistortionButton
            app.CorrectDistortionButton = uibutton(app.UIFigure, 'push');
            app.CorrectDistortionButton.ButtonPushedFcn = createCallbackFcn(app, @CorrectDistortionButtonPushed, true);
            app.CorrectDistortionButton.Position = [260 20 120 22];
            app.CorrectDistortionButton.Text = '校正畸变';

            % 创建SaveButton
            app.SaveButton = uibutton(app.UIFigure, 'push');
            app.SaveButton.ButtonPushedFcn = createCallbackFcn(app, @SaveButtonPushed, true);
            app.SaveButton.Position = [390 20 100 22];
            app.SaveButton.Text = '保存';

            % 创建StatusLamp
            app.StatusLamp = uilamp(app.UIFigure);
            app.StatusLamp.Position = [510 20 20 20];
            app.StatusLamp.Color = 'k'; % 初始状态为关闭（黑色）

            % 在所有组件创建后显示图形
            app.UIFigure.Visible = 'on';
        end
    end

    % 应用程序初始化和构造
    methods (Access = public)

        % 构造应用程序
        function app = CameraCalibrationApp
            % 创建和配置组件
            createUIFigure(app);

            % 在App Designer中注册应用程序
            registerApp(app, app.UIFigure);

            % 执行启动函数
            runStartupFcn(app, @startupFcn);

            if nargout == 0
                clear app
            end
        end

        % 应用程序删除前执行的代码
        function delete(app)
            % 删除应用程序时删除UIFigure
            delete(app.UIFigure);
        end
    end
end