classdef SimpleImageProcessorApp < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure               matlab.ui.Figure
        ImportImageButton      matlab.ui.control.Button
        HistogramButton        matlab.ui.control.Button
        LinearTransformButton  matlab.ui.control.Button
        LogTransformButton     matlab.ui.control.Button
        GammaTransformButton   matlab.ui.control.Button
        ImageAxes              matlab.ui.control.UIAxes
    end
    
    properties (Access = private)
        OriginalImage % 存储原始图像
        ImagePath     % 存储图像路径
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Button pushed function: ImportImageButton
        function onImportImageButtonPushed(app, event)
            % 打开文件对话框以选择图像
            [file, path] = uigetfile({'*.jpg;*.png;*.tif'});
            if isequal(file, 0)
                disp('User selected Cancel');
                return;
            else
                % 存储图像路径
                app.ImagePath = fullfile(path, file);
                % 读取图像并显示在轴上
                app.OriginalImage = imread(fullfile(path, file));
                imshow(app.OriginalImage, 'Parent', app.ImageAxes);
            end
        end

        % Button pushed function: HistogramButton
        function onHistogramButtonPushed(app, event)
            if isempty(app.OriginalImage)
                uialert(app.UIFigure, '请先导入图像！', 'Image Not Loaded');
                return;
            end
            % 将图像转为灰度图像
            grayImage = rgb2gray(app.OriginalImage);
            % 显示灰度直方图
            figure;
            imhist(grayImage);
            title('灰度图像直方图');
        end

        % Button pushed function: LinearTransformButton
        function onLinearTransformButtonPushed(app, event)
            if isempty(app.OriginalImage)
                uialert(app.UIFigure, '请先导入图像！', 'Image Not Loaded');
                return;
            end
            % 将图像转为灰度图像
            grayImage = rgb2gray(app.OriginalImage);
            % 进行线性灰度变换：例如，调整图像的亮度
            linearTransformedImage = imadjust(grayImage, [0.2, 0.8], [0, 1]);

            % 显示处理后的图像
            imshow(linearTransformedImage, 'Parent', app.ImageAxes);
            title(app.ImageAxes, '线性灰度变换');
        end

        % Button pushed function: LogTransformButton
        function onLogTransformButtonPushed(app, event)
            if isempty(app.OriginalImage)
                uialert(app.UIFigure, '请先导入图像！', 'Image Not Loaded');
                return;
            end
            % 将图像转为灰度图像
            grayImage = rgb2gray(app.OriginalImage);
            % 进行对数灰度变换
            logTransformedImage = log(double(grayImage) + 1);

            % 显示处理后的图像
            imshow(logTransformedImage, [], 'Parent', app.ImageAxes);
            title(app.ImageAxes, '对数灰度变换');
        end

        % Button pushed function: GammaTransformButton
        function onGammaTransformButtonPushed(app, event)
            if isempty(app.OriginalImage)
                uialert(app.UIFigure, '请先导入图像！', 'Image Not Loaded');
                return;
            end
            % 将图像转为灰度图像
            grayImage = rgb2gray(app.OriginalImage);
            % 进行伽马灰度变换，设置伽马值
            gamma = 0.5; % 伽马值可以根据需要调整
            gammaTransformedImage = imadjust(grayImage, [], [], gamma);

            % 显示处理后的图像
            imshow(gammaTransformedImage, 'Parent', app.ImageAxes);
            title(app.ImageAxes, '伽马灰度变换');
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off', 'Position', [100, 100, 800, 600]);

            % Create ImportImageButton
            app.ImportImageButton = uibutton(app.UIFigure, 'push');
            app.ImportImageButton.ButtonPushedFcn = createCallbackFcn(app, @onImportImageButtonPushed, true);
            app.ImportImageButton.Position = [50 20 100 22];
            app.ImportImageButton.Text = '导入图像';

            % Create HistogramButton
            app.HistogramButton = uibutton(app.UIFigure, 'push');
            app.HistogramButton.ButtonPushedFcn = createCallbackFcn(app, @onHistogramButtonPushed, true);
            app.HistogramButton.Position = [170 20 100 22];
            app.HistogramButton.Text = '直方图变换';

            % Create LinearTransformButton
            app.LinearTransformButton = uibutton(app.UIFigure, 'push');
            app.LinearTransformButton.ButtonPushedFcn = createCallbackFcn(app, @onLinearTransformButtonPushed, true);
            app.LinearTransformButton.Position = [290 20 140 22];
            app.LinearTransformButton.Text = '线性变换';

            % Create LogTransformButton
            app.LogTransformButton = uibutton(app.UIFigure, 'push');
            app.LogTransformButton.ButtonPushedFcn = createCallbackFcn(app, @onLogTransformButtonPushed, true);
            app.LogTransformButton.Position = [450 20 100 22];
            app.LogTransformButton.Text = '对数变换';

            % Create GammaTransformButton
            app.GammaTransformButton = uibutton(app.UIFigure, 'push');
            app.GammaTransformButton.ButtonPushedFcn = createCallbackFcn(app, @onGammaTransformButtonPushed, true);
            app.GammaTransformButton.Position = [570 20 140 22];
            app.GammaTransformButton.Text = '伽马变换';

            % Create ImageAxes
            app.ImageAxes = uiaxes(app.UIFigure);
            app.ImageAxes.Position = [20 60 760 500];

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App initialization and construction
    methods (Access = public)

        % Construct app
        function app = SimpleImageProcessorApp

            % Create and configure components
            createComponents(app)
        end
    end
end
