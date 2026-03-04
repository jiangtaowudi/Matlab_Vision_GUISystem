classdef CarSystem < matlab.apps.AppBase

% Properties that correspond to app components
properties (Access = public)
UIFigure matlab.ui.Figure
Button matlab.ui.control.StateButton
MATLABYOLOv2Label matlab.ui.control.Label
Image matlab.ui.control.Image
end

% Callbacks that handle component events
methods (Access = private)

% Code that executes after component creation
function startupFcn(app)
logo = imread("logo.png") ;
app.Image.ImageSource = logo ;
end

% Value changed function: Button
function ButtonValueChanged(app, event)
load YoloModel.mat
%% 2.1 读取图像
[file,path] = uigetfile("*.jpg;*.png;*.jpeg");
filepath = fullfile(path,file);
%% 2.2 目标检测
if file ~= 0
img = imread(filepath);
app.Image.ImageSource = img;
[bboxes,scores] = detect(detector,img);%利用训练好Yolov2模型进行检查
end
scores = strcat(string(round(scores,4)*100),"%");
%% 2.3 输出识别结果
if(~isempty(bboxes))
img = insertObjectAnnotation(img,'rectangle',bboxes,scores);
end
app.Image.ImageSource = img;
end
end

% Component initialization
methods (Access = private)
end

% Create UIFigure and components
function createComponents(app)

% Create UIFigure and hide until all components are created
app.UIFigure = uifigure('Visible', 'off');
app.UIFigure.Color = [0.9412 0.9412 0.9412];
app.UIFigure.Position = [100 100 640 480];
app.UIFigure.Name = 'MATLAB App';

% Create Image
app.Image = uiimage(app.UIFigure);
app.Image.Position = [188 142 265 251];

% Create MATLABYOLOv2Label
app.MATLABYOLOv2Label = uilabel(app.UIFigure);
app.MATLABYOLOv2Label.HorizontalAlignment = 'center';
app.MATLABYOLOv2Label.FontSize = 25;
app.MATLABYOLOv2Label.FontWeight = 'bold';
app.MATLABYOLOv2Label.Position = [26 405 590 52];
app.MATLABYOLOv2Label.Text = '基于MATLAB平台的YOLOv2目标检测系统';

% Create Button
app.Button = uibutton(app.UIFigure, 'state');
app.Button.ValueChangedFcn = createCallbackFcn(app, @ButtonValueChanged, true);
app.Button.Text = '开始检测';
app.Button.BackgroundColor = [0 0.4471 0.7412];
app.Button.FontSize = 20;
app.Button.FontWeight = 'bold';
app.Button.Position = [230 70 182 38];
end

% Show th