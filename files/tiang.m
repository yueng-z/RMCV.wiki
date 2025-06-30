% 假设你有一些 x 和 y 的数据
x=[1.44,1.91,2.23,2.48,2.95,3.57,4.09,4.45];
y =[112.7,85.2,69.5,60.7,48.8,39.2,33.3,28.5];

% 选择合适的拟合模型
fitType = fittype('a/x'); % 选择 y = a/x 的拟合模型

% 进行拟合
fitResult = fit(x', y', fitType);

% 输出拟合结果
disp(fitResult);

% 绘制拟合曲线和原始数据
plot(fitResult, x, y);