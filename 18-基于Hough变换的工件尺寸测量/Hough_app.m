function SizeMeasurementGUI
    % 创建图形窗口
    f = figure('Name', '工件尺寸测量', 'NumberTitle', 'off', 'Position', [100, 100, 650, 500]);
    
    % 创建UI控件
    uicontrol('Style', 'pushbutton', 'String', '上传图像', ...
        'Position', [50, 410, 100, 30], 'Callback', @uploadImageCallback);
    uicontrol('Style', 'pushbutton', 'String', '开始测量', ...
        'Position', [50, 350, 100, 30], 'Callback', @startMeasurementCallback);
    uicontrol('Style', 'pushbutton', 'String', '清除', ...
        'Position', [50, 290, 100, 30], 'Callback', @clearCallback);
    
    % 创建图像显示轴
    app.UIAxes = uiaxes('Parent', f, 'Position', [150, 60, 450, 380]);
    
    % 初始化handles结构体
    handles = struct();
    handles.figure = f;
    handles.image = [];
    handles.measurementType = '直线';
    handles.UIAxes = app.UIAxes;
    guidata(f, handles);
end

% 图像上传回调函数
function uploadImageCallback(hObject, ~, ~)
    handles = guidata(hObject);
    [file, path] = uigetfile({'*.jpg;*.png;*.bmp;*.jpeg', '图像文件(*.jpg, *.png, *.bmp, *.jpeg)'});
    if isequal(file, 0)
        disp('未选择文件');
        return;
    end
    fullFilePath = fullfile(path, file);
    try
        handles.image = imread(fullFilePath);
        imshow(handles.image, 'Parent', handles.UIAxes);
        guidata(hObject, handles);
    catch ME
        uiwait(errordlg(['读取图像时发生错误: ', ME.message], '错误'));
    end
end

% 开始测量回调函数
function startMeasurementCallback(hObject, eventdata, handles)
    handles = guidata(hObject);
    f = rgb2gray(handles.image);%转灰度
    f = im2bw(f);%二值化
    % figure;imshow(f);
    f1 = bwmorph(f,'close',Inf);
    f1 = bwmorph(f1,'thin',Inf);
    % figure;imshow(f1);
    [y1 x1]= find(f1 ==1);
    d = sqrt((x1(1) - x1(end) )^2 + (y1(1) - y1(end) )^2 );%求解直线两端坐标像素距离
    k = 10/d;%像素与实际尺寸换算系数
    %g = imread(handles.image);
    % figure;imshow(g);
    g = rgb2gray(handles.image);%转灰度
    g = im2bw(g);%二值化
    % figure;imshow(g);
    g1 = bwmorph(~g,'close',Inf);
    % figure;imshow(g1);
    g1 = bwmorph(g1,'remove',Inf);
    %figure;imshow(g1);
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

end

% 清除回调函数
function clearCallback(hObject, ~, handles)
    % 从GUI数据中获取当前图形句柄
    handles = guidata(hObject);
    
    % 清除图像显示轴上的所有内容
    cla(handles.UIAxes);
    
    % 重置图像变量为空
    handles.image = [];
    
    
    % 更新GUI数据
    guidata(hObject, handles);
end