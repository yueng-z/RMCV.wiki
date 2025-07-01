[飞书版本](https://nd9cpb0p0g.feishu.cn/docx/SnOXdlf5LoZ2igxZbdLcpJxpn5e)

## 引入
记录在RM战队期间所学知识

[RoboMaster官网](https://www.robomaster.com/zh-CN)

***

## **如何找到优质信息源?**

### **🔥**rmer爱看

[开源材料](https://docs.qq.com/sheet/DUFlaU0FHZk1QS0l1?tab=bb08j2)

[RoboMaster社区](https://bbs.robomaster.com/)

### **🔥救命啊\~**
[算法开源专栏](https://bbs.robomaster.com/wiki/4577)

[上交交龙战队博客](https://sjtu-robomaster-team.github.io/)

[君瞄](https://flowus.cn/lihanchen/share/facb28a9-5d34-42a7-9bc8-630a182c3571)

[vision_tutorial](https://github.com/NeoZng/vision_tutorial/tree/v1.0.0)

[了解CVandRoboMaster视觉组.pdf](files/CVandRoboMaster.pdf)


> 【RM2024赛季-视觉算法开源】华南师范大学-PIONEER战队
>
> https://bbs.robomaster.com/forum.php?mod=viewthread\&tid=23016\&fromuid=46617
>
>
>
> 项目框架入口：https://github.com/FaterYU/rm\_vision
>
> Docker镜像：https://github.com/FaterYU/rm\_vision/pkgs/container/rm\_vision
>
> 装甲板自瞄模块：https://github.com/FaterYU/rm\_auto\_aim
>
> 能量机关模块：https://github.com/FaterYU/rm\_buff
>
> 自瞄选板逻辑：https://github.com/FaterYU/rm\_auto\_aim?tab=readme-ov-file#选板逻辑
>
> 自瞄识别器主要更改：https://github.com/FaterYU/rm\_auto\_aim/tree/main/armor\_detector#findlights
>
> 自瞄跟踪器主要更改：https://github.com/FaterYU/rm\_auto\_aim/tree/main/armor\_tracker#extendedkalmanfilter
>
> 能量机关实现思路：https://github.com/FaterYU/rm\_buff?tab=readme-ov-file#文档
>
> 原rv框架（群u备份）：https://github.com/rm-vision-archive

> 华南理工大学华南虎究极开源媲美君瞄版本
>
> Github代码地址：https://github.com/cv-rmvl/rmvl.git
> 说明文档首页：https://cv-rmvl.github.io/
> 说明文档简介：https://cv-rmvl.github.io/master/d1/dfb/intro.html

### **🔥**计算机系学习文档

[ oi-wiki](https://oi-wiki.org/)

[ eBook分享大集合：主要以IT领域经典书籍收藏，以备不时之需。](https://github.com/zhangbc/eBooks)

[ 计算机系学生科协技能引导文档](https://docs.net9.org/)

[ VSCode插件配置](https://nd9cpb0p0g.feishu.cn/docx/SnOXdlf5LoZ2igxZbdLcpJxpn5e#share-VViwdfQSxoLmOJxXb0hcdhGynPs)

[ GitHub基本撰写和格式语法](https://docs.github.com/zh/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax)

***

## **师兄的脑子里**

[ 视觉组资料整理](https://nd9cpb0p0g.feishu.cn/docx/FhGMdu4BloZd30xNR2Ec59zLnEc)

[ rmcv101](https://github.com/deemoe404/rmcv/wiki/Robomaster-Machine-Vision-101)

***

## 概述

本赛季平衡步兵的自瞄算法是基于 OpenCV 的传统视觉和基于 CNN 的神经网络视觉一起实现的

流程图如下：

![](images/process.png)



***

## 串口通信

[ 机器视觉_通信协议](https://blog.csdn.net/weixin_41275726/article/details/102525639)

[ 串口通讯_c板串口](https://blog.csdn.net/u010750137/article/details/99995284?ops_request_misc=&request_id=&biz_id=102&utm_term=robomastera%E5%8F%91%E9%80%81%E4%B8%B2%E5%8F%A3&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduweb~default-1-99995284.142^v94^control&spm=1018.2226.3001.4187)

基于雷达、飞镖、步兵、哨兵后，传统的一个兵种的MINI-PC/NUC和STM32之间内部通信显得捉襟见肘，基于上述原因我们需要一个支持多个设备通信，数据包相互转发的传输层协议

在最简单的串口使用中，通信需要两条线路，一条用于发送，一条用于接收，在调试参数之前，视觉与电控需要提前对好**波特率、数据位、停止位、奇偶校验位**

一个简单的协议需要帧头，数据内容，帧尾

### ps:多串口模块

![](images/serial.jpg)

与电控测试串口通信时，如果一个串口模块跑自瞄，另一串口模块跑其他功能

①终端输入 **ls /dev/tty\* 查看是否有两个串口序列号**

②最先插入的串口模块一般为USB0

③如果自瞄用USB0通信，则其他功能要改非“ttyUSB0”的序列号

④串口板插入到USB3.0后，如果与另外串口板反过来装，则自瞄的数据会窜到另外一个串口模块

⑤每次拨动串口板后最好重启nuc



### 接收数据

| buffer\[0]    | 0x38                                                                                                                                                                                                                                                                                                                                                                                                                                                                    | 帧头      |
| ------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------- |
| buffer\[1]    | 收到的是8字节的，先与0x01/02/04/08提取出第0\~3位，再>>0\~3补0                                                                                                                                                                                                                                                                                                                                                                                                                             | 关机      |
| buffer\[1]    |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 符/装甲板   |
| buffer\[1]    |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 相机标定    |
| buffer\[1]    |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 红蓝方     |
| buffer\[2]    |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 弹丸射速    |
| buffer\[3-6]  |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 电机yaw   |
| buffer\[7-10] |                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | 电机pitch |
| buffer\[11]   | [CRC校验](https://blog.csdn.net/u013073067/article/details/86621770?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522172468960916800182775872%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D\&request_id=172468960916800182775872\&biz_id=0\&utm_medium=distribute.pc_search_result.none-task-blog-2~all~top_positive~default-2-86621770-null-null.142^v100^pc_search_result_base1\&utm_term=crc%E6%A0%A1%E9%AA%8C\&spm=1018.2226.3001.4187)(核对数据) | 帧尾      |

### 发送数据

| buffer\[0]    | 0x66 | 帧头     |
| ------------- | ---- | ------ |
| buffer\[1-4]  |      | Pitch  |
| buffer\[5-8]  |      | Yaw    |
| buffer\[9-12] |      | 子弹飞行时间 |
| buffer\[13]   |      | 距离     |
| buffer\[14]   | 0x11 | 帧尾     |

[ 串口](https://nd9cpb0p0g.feishu.cn/docx/MBN0d9eSmoot7oxulcWcaZoNnWC)



### 推荐

[ wjwwood/serial](https://github.com/wjwwood/serial)

***

## 图像模块

```c++
openParam->pszContent = sn;
status = GXOpenDevice(openParam, &hDevice);
```

启动相机的相机型号sn

```c++
if(aim){
    GXSetInt(hDevice, GX_INT_WIDTH, 1280);
    GXSetInt(hDevice, GX_INT_HEIGHT, 1024);
}
```

如果是自瞄模式(默认)，则对应图像分辨率1280\*1024

```c++
GX_FLOAT_RANGE gainRange;
GXGetFloatRange(hDevice, GX_FLOAT_GAIN, &gainRange);
GXSetFloat(hDevice, GX_FLOAT_GAIN, gainRange.dMax * gainFactor);
```

图像的增益即可用增益的比例\*最大增益系数

```c++
GXSetFloat(hDevice, GX_FLOAT_EXPOSURE_TIME, expoosureTime);
```

图像曝光时间expoosureTime

```c++
image = camera.getFrame(1, 1);
if (image.empty()) continue;//这行代码实则不能注释
```

考虑相机可能反着装在车上，此时可利用驱动去写图形上下，左右翻转的功能函数

```c++
Mat dst;
cvtColor(image, dst, COLOR_BGR2GRAY);
Scalar grayLight = mean(dst);
printf("%.2f\n",grayLight.val[0]);
```

打印采集图像的平均灰度值，个人认为云台水平时输出在30\~40为曝光增益较优调试结果

### 相机频闪

```c++
//使能采集帧率调节模式
status = GXSetEnum(hDevice, GX_ENUM_ACQUISITION_FRAME_RATE_MODE ,
GX_ACQUISITION_FRAME_RATE_MODE_ON);
// //设置采集帧率,假设设置为 10.0，用户按照实际需求设置此值
status = GXSetFloat(hDevice, GX_FLOAT_ACQUISITION_FRAME_RATE, 100.0);
status = GXSetEnum(hDevice, GX_ENUM_AA_LIGHT_ENVIRMENT, GX_AA_LIGHT_ENVIRMENT_NATURELIGHT);
GXSetBool(hDevice, GX_BOOL_COLOR_TRANSFORMATION_ENABLE, false); 
```

牺牲帧率让其与光源频闪同步

### **解开24赛季谜底--**&#x47;amma

相机支持 Gamma 校正。通常相机芯片的输出与照射在芯片感光面的光子是线性的，

Gamma 校正提供了一种输出非线性的[映射机制](https://zhida.zhihu.com/search?content_id=251370456\&content_type=Article\&match_order=1\&q=%E6%98%A0%E5%B0%84%E6%9C%BA%E5%88%B6\&zhida_source=entity)。Gamma 值在 0.5 \~ 1 之间，图像暗处

亮度提升；Gamma 值在 1 \~ 4 之间时，图像暗处亮度下降，如图 11-2 所示。不同 Gamma

值下，图像的明暗如表所示。相机默认不启用该功能

![Gamma曲线图](images/image-9.png)

在部分大恒相机的实际应用中，Gamma校正可以通过相机的设置菜单进行调节。用户可以根据具体需求调整Gamma值，以达到最佳的图像显示效果。

![](images/1736580775389.png)

```c++
status = GXSetEnum(hDevice, GX_ENUM_LIGHT_SOURCE_PRESET, GX_LIGHT_SOURCE_PRESET_OFF);
```

```c++
int nLutLength = 0;
status = GXSetFloat(hDevice, GX_FLOAT_GAMMA, dGammaParam);
void *pGammaLut;
do
{   
    VxInt32 DXStatus= DxGetGammatLut(dGammaParam, NULL, &nLutLength);
    if (DXStatus != DX_OK)
    {
        break;
    }
    //为 Gamma 查 找 表 申 请 空 间
    pGammaLut = new int[nLutLength];
    if (pGammaLut== NULL)
    {
        DXStatus= DX_NOT_ENOUGH_SYSTEM_MEMORY;
        break;
    }
    //计 算 Gamma 查 找 表
    DXStatus = DxGetGammatLut(dGammaParam, pGammaLut, &nLutLength);
    if (DXStatus != DX_OK)
    {
        break;
    }
}while(0);
```

***

## 装甲板

### 神经网络

数据集

**Labelme**

一款[图像标注](https://so.csdn.net/so/search?q=%E5%9B%BE%E5%83%8F%E6%A0%87%E6%B3%A8\&spm=1001.2101.3001.7020)工具

[ Labelme安装](https://blog.csdn.net/qq_41931453/article/details/125757449)

[ Labelme 标注软件 .exe下载、打包方法、32位(32bit)](https://blog.csdn.net/qq_32033383/article/details/127908706)

本套自瞄采用[飞桨](https://aistudio.baidu.com/projectoverview/public?kw=opencv\&ad-from=1940)训练的模型

[ 特征点检测（Landmark detection）](https://blog.csdn.net/csdn_xmj/article/details/117035861)

基于CNN的目标检测

[ 深度学习基础篇之深度神经网络（DNN）](https://blog.csdn.net/Fluentwater/article/details/130119720)

```c++
  blobFromImage(  InputArray image, 
                  double scalefactor=1.0, 
                  const Size& size = Size(),
                  const Scalar& mean = Scalar(), 
                  bool swapRB = false, 
                  bool crop = false,
                  int ddepth = CV_32F)

```

scalefactor：像素值进行一定的尺度缩放

swapRB：所以如果需要交换R和G，那么就要使swapRB=true

crop：如果crop裁剪为真，则调整输入图像的大小

ddepth, 输出blob的深度，选则CV\_32F or CV\_8U

![](images/image-11.png)



![](images/image-7.png)

![](images/image-10.png)

从而去得到检测到的装甲板的四个角点坐标，数字以及置信度

###### **预处理部分：**

![](images/image-5.png)

###### 输入部分：

![](images/image-6.png)

###### 后处理部分

![](images/image-8.png)

![](images/image.png)

![](images/image-1.png)



### 传统识别

```c++
std::vector<rm::Contour> contours;
//rm::Contour->typedef std::vector<cv::Point> Contour;
```

#### 灯条部分

```c++
std::vector<rm::LightBlob> lightBlobs;
```

![](images/diagram.png)

![](images/image-2.png)

```c++
void VerticesRectify(cv::RotatedRect &input(cv::RotatedRect box灯条信息), 
                     cv::Point2f *output(点集), 
                     RectType type = RECT_TALL) {
    input.points(temp);
    std::sort->return point1.y < point2.y
    output[0] = temp[2] 和 temp[3] 最小的; // left down
    output[1] = temp[0] 和 temp[1] 最小的; // left up
    output[2] = temp[0] 和 temp[1] 最大的; // right up
    output[3] = temp[2] 和 temp[3] 最大的; // right down
    this->size = {宽和高最小,宽和高最大};
}
```

![图1](images/image-3.png)

```c++
void FindLightBlobs(std::vector<rm::Contour> &contours, std::vector<rm::LightBlob> &lightBlobs, float minRatio (2),
                    float maxRatio (10), float tiltAngle (25), float minArea (80), float maxArea (1500), const cv::Mat &source,
                    bool fitEllipse) {
    lightBlobs.clear();
    source.channels() = 3;
    MatchLightBlob(const std::vector<cv::Point> &contour, float minRatio (2), float maxRatio (10), float tiltAngle (25),
                        float minArea (80), float maxArea (1500), cv::RotatedRect &lightBlobBox, bool fitEllipse) {
        contour.size() >= 6;
        80 < 轮廓面积 < 1500 ;
        cv::RotatedRect box = ellipse;
        2 < max(width, height) / std::min(width, height) < 10;
        如图1，左上角，angle<90时会加90°，如箭头所指的夹角。右下角，angle>90时会减90°，也如箭头所指的夹角
        if (abs(angle - 90) > tiltAngle) return false;//可以使得灯条趋于水平
    }
    lightBlobs.emplace_back(box, 红蓝方);
}
```

#### 装甲板部分

```c++
std::vector<rm::Armour> armours;
```

![](images/diagram-1.png)



![](images/image-4.png)

![](images/image-12.png)

```c++
if (lightBlobs.size() != 2) {
    throw std::runtime_error("Armour must be initialized with 2 rm::LightBlob (s).");
}
return lightBar1.center.x < lightBar2.center.x;// sort light blobs left to right
vertices[0] = lightBar.vertices[3];
vertices[1] = lightBar.vertices[2];
vertices[2] = lightBar.vertices[1];
vertices[3] = lightBar.vertices[0];
offsetL取如图distanceL的一半后进行四舍五入操作(offsetR distanceR同理)
```

![图1](images/image-13.png)

![图2](images/image-14.png)

![图3](images/image-15.png)

![图4](images/567db0f27ff8bef3028a546bd9c2e9a.jpg)



```c++
//vertices[4] -> icon[4]
void ExtendCord(cv::Point2f pt1(vertices[0]), cv::Point2f pt2(vertices[1]), float deltaLen(offsetL), cv::Point2f &dst1(icon[0]), cv::Point2f &dst2(icon[1])) {
    if (pt1.x == pt2.x) {
        icon[0].x = vertices[0].x;
        icon[1].x = vertices[0].x;
        if(vertices[0].y > vertices[1].y){
            icon[0].y = vertices[0].y + offsetL;
            icon[1].y = vertices[1].y - offsetL;
            //图1    
        }
        else//vertices[0].y < vertices[1].y
            //图2
    }
    else if(pt1.y == pt2.y){
        //图3
    }
    else{
        
    }
}
```

![图1](images/image-16.png)

![图2](images/image-17.png)



```c++
    void CalcPerspective(cv::Point2f input[4](vertices[0]), cv::Point2f output[4](vertices[0]), float outRatio(1.0)) {
        float maxHeight = fmax(leftHeight, rightHeight);
        cv::Size2f size((maxHeight * outRatio), maxHeight);
        //output[4] = 图2
    }
```

![图1](images/image-18.png)

![图2](images/1725116585160.png)



```c++
void FindArmour(std::vector<rm::LightBlob> &lightBlobs, std::vector<rm::Armour> &armours, float maxAngleDif (8),
                    float errAngle (24), float minBoxRatio (0.15), float maxBoxRatio (0.45), float lenRatio (0.654), rm::CampType enemy,
                    cv::Point2f attention, bool filter) {
    灯条数>=2且排序返回lightBlob1.center.x < lightBlob2.center.x
    for(0 -> i ->灯条数-1)
    {
        for(i+1 -> j -> 灯条数)
        {
            //-----------1----------
            rm::LightBlobOverlap(lightBlobs, i (leftIndex), j (rightIndex)) = false时才进下一循环
            等效于
            (leftIndex < 0 || rightIndex > lightBlobs.size() || rightIndex - leftIndex < 2 ) => return false
            如图1，当所有灯条中心x大于左且小于右且 lowerY < 所有灯条中心的y < UpperY
            则return true 否则return false
            if (angleDif > maxAngleDif) continue;//i的angle - j的angle <=8
            //-----------2----------
            float heightI = lightBlobs[i].size.height;
            float heightJ = lightBlobs[j].size.height;
            float ratio = std::min(heightI, heightJ) / std::max(heightI, heightJ);
            if (ratio < lenRatio) continue;
            //-----------3----------
            BoxRatio = ( max / dis ) * (L / min);
            if (abs(lightBlobs[i].center.y - lightBlobs[j].center.y) > ((lightBlobs[i].size.height + lightBlobs[j].size.height) / 2))
            continue;
            //-----------4----------
            if (lastJ == i) {//即 i = -1
                if (yDifHistory < yDiff) {
                    armours.pop_back();
                } else {
                    continue;
                }
                yDifHistory = yDiff;
                lastJ = j;//移除最后一项
            }
            armours.push_back
            
        }
    }
    if (rank && armours.size() > 1) {
        std::sort(armours.begin(), armours.end(), [](const rm::Armour &armour1, const rm::Armour &armour2) {
            return armour1.rank < armour2.rank;
        });
    }                        
}
```

梦开始的地方
[ 装甲板识别](https://blog.csdn.net/qq_64659054/article/details/126674590?ops_request_misc=&request_id=&biz_id=102&utm_term=opencv%E8%AF%86%E5%88%AB%E8%A3%85%E7%94%B2%E6%9D%BFc++&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduweb~default-5-126674590.142^v73^insert_down3,201^v4^add_ask,239^v2^insert_chatgpt&spm=1018.2226.3001.4187)

[ 《零基础入门RM视觉》装甲板识别详解](https://blog.csdn.net/Burp_Boom/article/details/112972219?ops_request_misc=&request_id=&biz_id=102&utm_term=%E8%A3%85%E7%94%B2%E6%9D%BF%E8%AF%86%E5%88%AB&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduweb~default-0-112972219.142^v73^insert_down3,201^v4^add_ask,239^v2^insert_chatgpt&spm=1018.2226.3001.4187)

[ Robomaster基于传统算法的视觉识别教程](https://blog.csdn.net/weixin_45685193/article/details/123112639?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522167750260216782428688365%2522%252C%2522scm%2522%253A%252220140713.130102334.pc%255Fall.%2522%257D&request_id=167750260216782428688365&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~first_rank_ecpm_v1~rank_v31_ecpm-3-123112639-null-null.142^v73^insert_down3,201^v4^add_ask,239^v2^insert_chatgpt&utm_term=%E8%AF%86%E5%88%AB%E6%A1%86%E5%87%BA%E7%BA%A2%E8%89%B2%E7%81%AF%E6%9D%A1&spm=1018.2226.3001.4187)

[ 基于OpenCV的RoboMaster装甲识别](https://blog.csdn.net/qq_42500340/article/details/123011232?utm_medium=distribute.pc_relevant.none-task-blog-2~default~baidujs_utm_term~default-4-123011232-blog-112972219.235^v39^pc_relevant_anti_vip_base&spm=1001.2101.3001.4242.3&utm_relevant_index=7)

### Roi

在[计算机视觉](https://so.csdn.net/so/search?q=%E8%AE%A1%E7%AE%97%E6%9C%BA%E8%A7%86%E8%A7%89\&spm=1001.2101.3001.7020)中，ROI代表感兴趣区域（Region of Interest），它是指图像或视频中被指定为需要特别关注或处理的区域。ROI可以帮助减少计算量，并且在处理大型图像或视频时可以提高处理效率。

![](images/diagram-2.png)

通过是否短识别来赋不同逻辑的roi，且对roi扩大一定程度，让识别后几帧都在roi内



### 数字识别

在哨兵中，通过 SVM 对数字进行分类，从而进行优先级处理

[ SVM](https://nd9cpb0p0g.feishu.cn/docx/XeKvd2DhFo93wlxjOJNc5rCpnJg)

```c++
cv::Mat M  = getPerspectiveTransform(src_pots, dst_pots);
```

dst\_pots:output\_width - 1 \* output\_height - 1

src\_pots:识别出装甲板的四个角点

M:透视变换矩阵

```c++
warpPerspective(image, outputimg, M, Size(output_width, output_height)); 
```

outputimg:输出效果图

![](images/image-19.png)

```c++
    int response = (int)svm->predict(p);
    return response;
```

数据预测

[ 手把手教你基于SVM的数字识别](https://blog.csdn.net/Gen_TiC/article/details/135934066)

***

## 位姿解算
[ 东南大学机器人俱乐部3SE战队算法组第四次培训——杂七杂八速成](https://www.bilibili.com/video/BV1tY4y1A7jd/?spm_id_from=333.1007.0.0&vd_source=95a6b4747d928a53e8985fb0fe78333d)

[ solvePnP](https://www.cnblogs.com/champrin/p/17643086.html)

[ 坐标系](https://nd9cpb0p0g.feishu.cn/docx/WG5OddCv2osVFGxkQgncOiNdn8g)

[RM视觉赛季总结-第二部分-装甲板坐标解算](https://zhuanlan.zhihu.com/p/419868049)



### 求距离

```c++
if(request.Enemy == rm::CAMP_BLUE) {
    rm::SolvePNP(armours[0].vertices, cameraMatrix, distCoeffs, {7.6, 7.6}, tvecs, rvecs);
} else if(request.Enemy == rm::CAMP_RED) {
    rm::SolvePNP(armours[0].vertices, cameraMatrix, distCoeffs, {7.2, 7.2}, tvecs, rvecs);
}
```

通过pnp解算可以得到平移、旋转向量

```c++
double d = rm::SolveDistance(tvecs);
double SolveDistance(cv::Mat &translationVector) {
    return sqrt(pow(translationVector.at<double>(0), 2) + pow(translationVector.at<double>(1), 2) +
                pow(translationVector.at<double>(2), 2));
}
```

![通过相机坐标系的三个分量进行勾股融合得到距离](images/image-20.png)



### 求高度

欲求相对高度，必须要知道的是摄像头与目标所成连线相对大地的高度

![图1](images/image-21.png)

![图2](images/image-22.png)

![图3](images/image-23.png)



```c++
double h = translationVector.ptr<double>(0)[1];
double d = translationVector.ptr<double>(0)[2];
double dPitch = -atan2(h, d) + motorAngle;
/*
-atan2(h, d)
往上抬 h为正，则-atan2(h, d)表示往负方向（往下）抬个-atan2(h, d)度
往下抬 h为负，则-atan2(h, d)表示往正方向（往下）抬个--[atan2(h, d)]度
*/
/*
motorAngle == request.GimbalPitch
request.GimbalPitch = (float)((fairAngle - request.GimbalPitch) / 8191.0f * CV_2PI);
fairAngle 是可在电控得知的水平编码值
fairAngle - request.GimbalPitch 水平编码值减去Pitch编码器值
8191.0f * CV_2PI 编码器值转角度值
往上抬 最终request.GimbalPitch为正
往下抬 最终request.GimbalPitch为负
*/
/*
dPitch
1、让电控看电机来判断正负
2、如果往上抬为负，则含义为-atan2(h, d) + motorAngle
   如果往上抬为正，则含义为-atan2(h, d) - motorAngle
两个角分量相加，得到对地的角度
*/
return d * tan(dPitch);//枪管到装甲板高度
```



***

## 重力补偿

### 物理公式版

![通过空气阻力系数，大气密度，迎风面积可以得出空气阻力](images/6d0831fa98b182541799e6ab5203b2b.jpg)

![飞行时间t取大于0且t1(速度与初速度同向)、t2(速度与初速度反向)间较小者](images/image-24.png)

![重力补偿部分采用牛顿运动学定律推导出的抛射角公式](images/1725530247791.jpg)

![对电控发来的理想射速speed转为现实射速Speed](images/image-25.png)

![](images/image-26.png)

![](images/image-27.png)

**平滑补偿角**

```c++
float weightAngel, flightTime;
float evalAngels = 0.0;
getWeightAngel(request.FireRate, d * 0.01, weightAngel, flightTime, h * 0.01);
weightANgles[weightAngleNumber] = weightAngel;
weightAngleNumber += 1;
if(weightAngleNumber == 10) weightAngleNumber = 0;
for(auto angle:weightANgles)    evalAngels += angle;//每一帧循环evalAngels都置0
result.pitchAngle -= evalAngels/10.0;//因为每次循环都要/10，目的为了平滑weightANgles
```

![](images/0936059a387216ee99531c1d3884d81.jpg)

[重力补偿.pdf](files/weight.pdf)



### 定值补偿版

24赛季规定步兵以30m/s射速发射 17mm 荧光弹丸，由于空气阻力及其他因素影响，弹道不能由弹速、云台仰角、重力加速度计算得出。可以参考的方案有忽略垂直方向空气阻力、收敛法、数学建模等方式，这些方法大都仅在某些距离上表现好，在步兵机器人可击打区域整体表现较差。我们提取特定角度步兵弹道曲线去拟合。

在solvepnp算出来能连续识别的距离为2-6.5米，则距离拟合函数的自变量，每隔一段距离（0.5m）做固定抬头补偿，因变量则为抬头补偿后的pitchAngle差。

```c++
cout<<"dis "<< d * 0.01<<endl;
float x;
result.pitchAngle += -evalAngels/10.0+x;
cout<<"textp "<< -evalAngels/10.0+x<<endl;
//这里-evalAngels/10.0+x可以理解为抬头补偿的一个总和
```

所有距离做落点记录然后把数据放matlab拟合得到二次函数公式y = ax²+bx+c，x对应距离，y对应抬头补偿角。

[ttfit.m](files/ttfit.m)

```matlab
% 假设你有一些 x 和 y 的数据
x=[1.690,2.40,2.80,3.17,3.35,3.63,4.04,4.19,4.53,4.74,5.26,5.90,6.4,7.07];
y =[1.189,0.223,-0.277,-0.67,-0.908,-1.229,-1.76,-1.70,-1.93,-2.12,-2.54,-3.69,-3.20,-3.66];

% 选择合适的拟合模型
fitType = fittype('poly2'); % 选择二次多项式拟合模型

% 进行拟合
fitResult = fit(x', y', fitType);

% 输出拟合结果
disp(fitResult);

% 绘制拟合曲线和原始数据
plot(fitResult, x, y);
```

![matlab拟合出来的p1，p2，p3](images/image-28.png)

```c++
float fitweight(double dis)
{
    float p1=0.09329;
    float p2=-1.732;
    float p3=3.854;
    float tp=p1*dis*dis+p2*dis+p3;
    return tp;
}
```

最后再把tp加到pitchAngle里



***

## 普通预测
[RoboMaster视觉教程 目标预测](https://blog.csdn.net/u010750137/article/details/101562648?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522169478679116800192210421%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=169478679116800192210421&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduend~default-1-101562648-null-null.142^v94^control&utm_term=robomaster%20%E9%A2%84%E6%B5%8B&spm=1018.2226.3001.4187)

[卡尔曼滤波超详细推导和理解举例](https://blog.csdn.net/Fosu_Chenai/article/details/113112833?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522169493938816800188596105%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=169493938816800188596105&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduend~default-1-113112833-null-null.142^v94^control&utm_term=robomaster%E5%8D%A1%E5%B0%94%E6%9B%BC%E9%A2%84%E6%B5%8B&spm=1018.2226.3001.4187)

[卡尔曼滤波器及其在云台控制中的应用](https://zhuanlan.zhihu.com/p/38745950)

### 参考过的几套

野狼！！！
[WolfVision](https://github.com/wildwolf-team/WolfVision_2023)

### 在收藏夹吸灰

北理珠
[YIHENG_ZHBIT_VISION](https://github.com/Brauzz/YIHENG_ZHBIT_VISION/tree/infantry)

老古董
[ 全角度高速稳定装甲板识别卡尔曼预测算法](https://bbs.robomaster.com/article/6101)

### 卡尔曼滤波

[ 跟踪滤波](https://nd9cpb0p0g.feishu.cn/docx/SV6MdaHbGoAxRHxU9NJcjYRMnBh)

**数学公式推导合集**
[ DR_CAN的个人空间](https://space.bilibili.com/230105574/channel/collectiondetail?sid=1814741)

### 华南理工华南虎战队
[ 从放弃到精通！卡尔曼滤波从理论到实践~](https://www.bilibili.com/video/BV1Rh41117MT/?spm_id_from=333.337.search-card.all.click)

[卡尔曼滤波Clang.pdf](files/Clang.pdf)



***

## 击打前哨站
[ RM2024-英雄视觉开源 华中科技大学-狼牙](https://bbs.robomaster.com/article/41998)

### 思路一

采样
[ 前哨站中部装甲板击打策略](https://www.cnblogs.com/newsun-boki/p/16142850.html#_label0)

### 思路二

云台不动

转速\*t=弹丸飞行时间\*射速

通过调整t来让弹丸打到装甲板

### 思路三

整车观测之前哨模式



***

## 整车观测

### 可以试试

#### 朝向角

[tiang.m](files/tiang.m)

[ 再浅谈球状模型](https://blog.csdn.net/m0_73658661/article/details/137017987?spm=1001.2014.3001.5502)

#### 滞后的击打策略

[ 反-快速小陀螺](https://www.bilibili.com/video/BV1Zu4y1C7AN/?spm_id_from=333.999.0.0&vd_source=95a6b4747d928a53e8985fb0fe78333d)

### 降自由度

[ 青工会技术答辩-上海交通大学-步兵自瞄和英雄反前哨视觉算法](https://www.bilibili.com/video/BV1vX4y1W7U7/?spm_id_from=333.999.0.0&vd_source=95a6b4747d928a53e8985fb0fe78333d)

### 运动预测

[ RoboMaster 2019 击打小陀螺](https://jachinshen.github.io/robomaster/2019/09/10/RoboMaster-2019-%E5%8F%8D%E5%B0%8F%E9%99%80%E8%9E%BA.html)

1. **预测（Prediction）**：根据当前状态和非线性模型预测下一状态。

2. **更新（Update）**：使用观测值和非线性观测模型来校正预测状态。

**为了满足更深的需要，若目标系统为非线性系统，需要对卡尔曼滤波的公式做出一定修改，从而提出了扩展卡尔曼（Extended Kalman Filtering，简称 EKF）**

https://homes.cs.washington.edu/\~todorov/courses/cseP590/readings/tutorialEKF.pdf

**华南师范大学君瞄ekf部分**

[ 4.9君直播录屏](https://www.bilibili.com/video/BV1oX4y167RP/?spm_id_from=333.880.my_history.page.click&vd_source=fd841e3655f2e6f45827acd2780918d4)

**部分推导笔记**

![泰勒级数—非线性模型线性化](images/image-29.png)

![](images/image-30.png)

![对于二次模型](<images/formula.png>)

系统有误差，无法在真实点线性化，这一刻的值因此需在上一刻线性化

误差都没有办法得到结果，所以假设为0

![过程方程线性化](images/image-31.png)

![测量方程](images/image-32.png)



![](images/image-33.png)

![代入卡尔曼预测公式后](images/image-34.png)

### 尝试写时看的开源

[RM2024赛季-反陀螺及能量机关算法开源 西北工业大学](https://bbs.robomaster.com/article/9508)

### 恒定速度运动和恒定加速度运动

[滤波笔记二：运动模型（CV&CA&CTRV）](https://blog.csdn.net/ouok000/article/details/125999213)

***

## 基地吊射

### 思路一

做R0数据集

pnp解算英雄到R0距离再加上R0到基地位置

[RM2022深圳大学RobotPilots战队年度技术突破奖-吊射英雄.pdf](<files/RobotPilots.pdf>)

### 思路二

长焦镜头绿灯识别+pnp

### 思路三

长焦镜头数字识别

### 思路四

[厦门大学 RCS 英雄吊射 赛季规划.pdf](<files/RCS.pdf>)



***

## 能量机关

[ 大能量机关->深入傅里叶应用](https://nd9cpb0p0g.feishu.cn/docx/DHHhdwZJ3oYsWzxkctfcO5BhnTl)

能量机关的扇叶相比装甲板要复杂一些，未击打过的扇叶中间有一个箭头型流动的灯条，末端则是一个闭合的矩形边框。已经激活的装甲板的两侧灯条也会亮起，并且中间的灯条停止流动。

中心还有一个”R“标。&#x20;

### 旋转函数拟合

小能量机关是匀速转动的，因此在得到拟合圆之后实际上就可以直接预测击打位置了

大能量机关的旋转策略如下：

![](images/image-35.png)

#### 傅里叶拟合

![](images/image-36.png)



### 双模式切换

```c++
enum AimMode {
    AIM_COMBAT = 0, AIM_NORMAL_BUFF = 1, AIM_BUFF = 2, AIM_SNIPE = 3
};
    
int main(int argc, char *argv[])
{
    auto lastMode = AIM_COMBAT;
    while (/*camera working*/)
    {
        if(request.Mode == AIM_COMBAT){
            if (lastMode != AIM_COMBAT) {
                //restart camera
                lastMode = AIM_COMBAT;
            }
            //aiming code
        }
        if(request.Mode != AIM_COMBAT){
            if (lastMode == AIM_COMBAT){
                //restart camera
                //restart buff message 
            }    
            //buff code
        }
    }
 }
```



### 初始化

每次开符时，对Detector\_类进行初始化

```c++
detector_.init = 0;
std::cout<<"Target the rune!"<<std::endl;
```

### 24-5-22版

#### 封装API

```c++
bool FitTool::run(firstKalman buff_filter_, ArmorState armor_state,AimMode Mode)
{
    switch (Mode){
        case AimMode:: AIM_NORMAL_BUFF://小符
            return runNormalRune(buff_filter_,armor_state);
        case AimMode:: AIM_BUFF://大符
            return runRune(buff_filter_,armor_state);
        case AimMode:: AIM_COMBAT:
            return false;
        default:
            return false;
    }
}
```

#### 解算

```c++
if (能量机关旋转方向初始化)
{   
    if (大符拟合初始化) {
       //解算击打
       return true;
    }else{
       //拟合函数
    }  
    return false;
}
```

#### 大能量机关拟合

[IRobot能量机关击打技术报告.pdf](files/IRobot.pdf)

![](images/image-37.png)

```c++
/*
2nπ/N 即为⽬标信号 g(k) 的各频率分量中所占⽐重最⼤的分量,当 F(n) 的模 |F(n)| 最⼤时,f(k) 的⻆频率
n : 1.884 / (2 * M_PI) * N
f_k : (fitting_data[i].angle_speed - (2.090 - _a))
k : (1,fitting_data.size())
_N : 角速度采样数N
DT : 采样时间间隔，单位：秒
 */
 /**
 *  @brief  离散傅里叶获得正弦项值
 */
 f_k * sin(2.0 * M_PI * (double)n / (double)_N * (double)k * DT);
 /**
 *  @brief  离散傅里叶获得余弦项值
 */
 f_k * cos(2.0 * M_PI * (double)n / (double)_N * (double)k * DT);
```

![](images/image-38.png)

```c++
c += get_F_c();
s += get_F_s();
```

![](images/image-39.png)

```c++
_w = （max->（1.884 / (2 * M_PI) * N），（2.0 / (2 * M_PI) * N）） / (double)N * 2.0 * M_PI;
_a = get_F(max_value) / (double)N * 2.0;
```

### 24-7-11版

#### 识别

##### PreprocessImage<=>SetImg

对输入图像进行预处理

cv::Mat thres\_whole:cvtColor->threshold

cv::Mat color:(channels\[0/2]-channels\[2/0])->threshold

binary = color & thres\_whole;

&：每个像素的像素值按位与，可以用来遮盖非感兴趣区，其中的像素值为0表示不关心的区域



##### 在输入图像中寻找可能的靶标

###### 在 C++ 接口中，`cv::findContours` 的函数原型通常如下

```c++
void cv::findContours(InputOutputArray image, OutputArrayOfArrays contours, OutputArray hierarchy, int mode, int method, Point offset=Point())
hierarchy（可选）：用于存储轮廓之间的层次结构信息的容器
```

###### 再通过ContourArea()来筛选

[ cv2.contourArea函数详解](https://blog.csdn.net/qq_38308388/article/details/129280461?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522FF8FB39F-0DB1-4CB4-9640-2F9C0FD32969%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=FF8FB39F-0DB1-4CB4-9640-2F9C0FD32969&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~top_click~default-1-129280461-null-null.142^v100^pc_search_result_base1&utm_term=contourArea&spm=1018.2226.3001.4187)

###### 轮廓层级关系\&RETR\_TREE

[ (十二) findContours函数的hierarchy详解](https://blog.csdn.net/lx_ros/article/details/126258801?ops_request_misc=%257B%2522request%255Fid%2522%253A%252259FA158E-7EEC-4025-ADB8-29AC410B0E51%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=59FA158E-7EEC-4025-ADB8-29AC410B0E51&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~sobaiduend~default-1-126258801-null-null.142^v100^pc_search_result_base1&utm_term=findcontours%20hierarchy&spm=1018.2226.3001.4187)

```c++
cv::findContours(binary_img, contours, hierarchy, cv::RETR_TREE, cv::CHAIN_APPROX_SIMPLE);
RETR_TREE 算法提取所有的轮廓，并返回所有轮廓之间的嵌套关系。
```

![](images/image-40.png)

```c++
auto r_rect = cv::minAreaRect(contours[i]);
```

###### 轮廓的圆度

```c++
float area = cv::contourArea(contours[i]);
float perimeter = cv::arcLength(contours[i], true);
float ratio = 4 * CV_PI * area / (perimeter * perimeter);
```

据GPT

`ratio` 的计算是基于轮廓的面积和周长，具体来说，它用于评估轮廓的圆度。

![](images/image-41.png)



##### 扇叶圆心找到R标

```c++
findContours(binary_img, contours ,hierarchy, cv::RETR_EXTERNAL, cv::CHAIN_APPROX_NONE);
```

![](images/image-42.png)

范式求距离

```c++
float dist = cv::norm(R标.center - target扇叶.center);
```



#### 粒子群

[ 粒子群算法](https://nd9cpb0p0g.feishu.cn/docx/QQt3dyhLoon7TCxkhn1cg8NmnLh)

#### 大能量机关及注意事项

[ 能量机关 ](https://nd9cpb0p0g.feishu.cn/docx/TNwzdcyCzozDRJxkGwmcaR3QnLh)

### 推荐

[ RuneLab](https://github.com/SnocrashWang/RuneLab)

***

## **估计超前量**

根据得到的运动学模型，我们假定现在已经能够获取目标运动的较为可靠的信息。首先我们需要对所有可能产生滞后和延时的环节进行统计

例如

![](images/image-43.png)

![](images/image-44.png)

子弹飞行时间最少将占据2/3以上的时间，因此距离的解算和弹道模型是否准确是超前量估计最重要的问&#x20;

题

1、选择利用下位机的定时器、C++中的 chrono 库对软件部分的时间开销进行定量测算，然后实时&#x20;

更新需要超前的时间。

2、“忽略”和“不重要”的项目总耗时进行**拟合**，而其他的部分还是通过计算得到

3、最暴力的方法是只考虑子弹飞行时间，将剩下所有开销视作黑箱，通过实弹测试获取数据，把超前量当作距离目标的函数进行拟合

**测试某功能所需时间**

```c++
int64 t1,t2;
t1 = getTickCount();
//、、、
t2 = getTickCount();
cout<<(t2 - t1)*1000/getTickFrequency()<<endl;
```

***

## 调参

[ 调参](https://nd9cpb0p0g.feishu.cn/wiki/wikcnu3GNQF3b9KSBoR82jyAeyg)



## 视频内录

获取当前时间

```c++
String getCurrentTimeStr()
{
    time_t t = time(NULL);
    char ch[64] = {0};
    strftime(ch, sizeof(ch) - 1, "%Y-%m-%d %H:%M:%S", localtime(&t)); //年-月-日 时-分-秒
    return ch;
}
```

内录函数

```c++
    cv::VideoWriter writerAim("output2=.avi", cv::VideoWriter::fourcc('X', 'V', 'I', 'D'), 210, cv::Size(1280, 1024));
    int i = 3000;
    while (i--)
    {
        cv::Mat frame;
        //、、、
        writerAim.write(frame);
    }
    writerAim.release();
```

字符设备释放

释放open()向内核申请的所有资源

```c++
if(reading) stream_reader.release();
else stream_writer.release();
```

展示小装甲模块识别的可视化程序运行效果

```c++
queue<Mat> writeimg;
if(nn_figure_out == true) nnimg.push(image);//如果没有这条，程序会自动停止运行
rm::debug::DrawLightBlobs(lightBlobs, image, -1);               
rm::debug::DrawArmours(armours, image, -1);
writeimg.push(image);


Mat a = writeimg.front().clone();
writerAim << a;
writeimg.pop();
```



## rmcv2.0

### 优化方面

#### **线程个数修改**

原来的

```c++
thread readThread//读串口
thread sendThread//发送
thread detectionThread//主线程
thread nnThread//神经网络
```

增加为

```c++
thread serial_thread//读串口
thread frame_thread//相机
thread process_thread//识别
thread tracking_thread//跟踪
thread debug_thread//调试窗口
thread sendThread//发送
```



#### 串口初始化

```c++
    if (buffer[0] != 0x38)
    {
        return false;
    }

    if (buffer[11] != rm::LookupCRC(buffer, 11))
    {
        return false;
    }
```

帧头帧尾如果没对齐，从 return false 改为 初始化

```c++
        if (buffer[0] != 0x38 ||
            buffer[23] != rm::lookup_CRC(buffer, 23))
        {
            if (error_counter++ > 10)
            {
                serial.destroyed();
                status = serial.initialize("/dev/ttyUSB0", B460800);
                error_counter = 0;
            }
            std::cout << "error: " << error_counter << std::endl;
            continue;
        }
```

#### 手眼标定
[ 3D视觉工坊-手眼标定](https://blog.csdn.net/z504727099/article/details/115494147)

读取存储的三轴

```c++
fs["data"] >> gryo_data;
fs.release();
```

相机与陀螺仪的旋转和位移矩阵

```c++
z = gryo_data.at<double>(i, 1),
y = gryo_data.at<double>(i, 0),
x = gryo_data.at<double>(i, 2);
auto r = rm::utils::euler2matrix(x, y, z);//欧拉角->旋转矩阵
R_gripper2base.push_back(r);
t_gripper2base.push_back(cv::Mat::zeros(3, 1,CV_64F));
```

HandEye得h\_base2gripper

```c++
cv::Mat R_cam2gripper, t_cam2gripper;
calibrateHandEye(R_gripper2base, t_gripper2base, rvecs, tvecs, R_cam2gripper, t_cam2gripper);
cv::Mat h_gripper2camera = cv::Mat::eye(4, 4, CV_64F);
R_cam2gripper.copyTo(h_gripper2camera(cv::Rect(0, 0, 3, 3)));
t_cam2gripper.copyTo(h_gripper2camera(cv::Rect(3, 0, 1, 3)));
```

#### 欧拉角->旋转矩阵

```c++
const auto r = rm::utils::euler2matrix(frame->package.roll, frame->package.pitch, frame->package.yaw);
```

#### 预处理

```c++
if (target == CAMP_GUIDELIGHT)//裁判系统
{
    auto gray = channels[1] - channels[2];
    inRange(gray, lower_bound, 255, binary);
}
else
{
    auto gray = channels[target == CAMP_BLUE ? 0 : 2] - channels[target == CAMP_BLUE ? 2 : 0];
    inRange(gray, lower_bound, 255, binary);
}
// close operation
//...
```

#### Iou

![](images/image-45.png)

Iou大->A∩B大 或 A∪B小

设A为固定拟合区间

则B范围与A∩的范围大 或 A与B∪的范围小

∴B与A需尽量贴近

IoU > 0.5即 ∩＞0.5∪

***

## 杂七杂八

> [ 调参工具&可视化](https://nd9cpb0p0g.feishu.cn/docx/YcN5dGyxOoZNCLxjShFcUHWRnSd)
>
> [ eigen库](https://nd9cpb0p0g.feishu.cn/docx/Bpf2dwbwyoOlzzxW7TicufcPnBh)
>
> [ vscode配置opencv\&C/C++\&Python](https://nd9cpb0p0g.feishu.cn/docx/DJ1qdMUMpoV0YDx88O2cCwRjnXR)
>
> [ ROS](https://nd9cpb0p0g.feishu.cn/docx/UOfZdomW9o6YzQxyNl9cdWrVnrj)

***

## Opencv

[ OpenCV 中文文档 4.0.0](https://opencv.apachecn.org/)

[ opencv_C++ 入门强推！！！](https://www.bilibili.com/video/BV1Q54y1z7kz/?spm_id_from=333.337.search-card.all.click&vd_source=95a6b4747d928a53e8985fb0fe78333d)

[ OpenCV入门 C++版](https://blog.csdn.net/Star_ID/article/details/122656593?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522168008745716800222849761%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=168008745716800222849761&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~top_positive~default-1-122656593-null-null.142^v77^insert_down38,201^v4^add_ask,239^v2^insert_chatgpt&utm_term=c%2B%2B%20opencv&spm=1018.2226.3001.4187)

在程序编写时，若采用double类型，之后矩阵运算也要用float定义

**OpenCV教程**

[ OpenCV-Python实战（1）——OpenCV简介与图像处理基础](https://blog.csdn.net/LOVEmy134611/article/details/119489496?ops_request_misc=%257B%2522request%255Fid%2522%253A%2522164636464216780265479889%2522%252C%2522scm%2522%253A%252220140713.130102334..%2522%257D&request_id=164636464216780265479889&biz_id=0&utm_medium=distribute.pc_search_result.none-task-blog-2~all~top_positive~default-1-119489496.pc_search_insert_ulrmf&utm_term=opencv&spm=1018.2226.3001.4187)

> [ Opencv基本数据类型](https://nd9cpb0p0g.feishu.cn/docx/L1SSdzOGZoXAtfxCD33cd0r5nFg)
>
> [ imgproc模块](https://nd9cpb0p0g.feishu.cn/docx/VUv9dKDCooBKlWx2l7Ec07NGnLf)
>
> [ imgcodecs\&videoio\&highgui模块](https://nd9cpb0p0g.feishu.cn/docx/MYzndmdrEoY5POxurC6c4ivrnDe)

***

## C++编程
[ 神经元猫 合集·Cherno C++ 中文
](https://space.bilibili.com/364152971/channel/collectiondetail?sid=13909)

[ 浙江大学 C++ 翁恺老师](https://www.bilibili.com/video/BV1dE41167hJ/?spm_id_from=333.337.search-card.all.click&vd_source=95a6b4747d928a53e8985fb0fe78333d)

上手练习

[ C&C++程序设计（计算机程序设计）](https://www.educoder.net/paths/co8zyp75)

> [ Part1](https://nd9cpb0p0g.feishu.cn/docx/ZUofdBldtoCRVpx2Etqciz5nnkc)
>
> [ Part2](https://nd9cpb0p0g.feishu.cn/docx/Ulz6dW3Faoy0jrxpR3vcI7UZnEc)
>
> [ Part3](https://nd9cpb0p0g.feishu.cn/docx/M3WMdtae7oSR1cxlyNBcQJfanth)

***

## 硬件

### 小电脑

[ 自启动脚本](https://nd9cpb0p0g.feishu.cn/wiki/wikcn98TRv1F3jTrWHY6eoBLoW1)

系统安装以及清理内存

[ NUC及Linux系统配置](https://nd9cpb0p0g.feishu.cn/docx/IOJkd8ik0ogXKxxGtoCcHXUnngg)

### 相机

[ 工业相机](https://nd9cpb0p0g.feishu.cn/docx/EGqed064XojesHxHVQec0VfenGe)



***

## 组间相关合作

### 与电控

相关通信协议的商定，对齐时间戳，PID

### 与机械

相关硬件的安装与保护措施

如：相机调焦，小电脑调试等是否便捷

### 与电路

串口板线序，小电脑电源线，CAN线

任意一根线材磨损松动都可能导致视觉寄掉

### 与操作手

击打优先级，近战/远战(装甲板能够识别的范围、景深)



***

## 未来可能优化方向

***

## 调试素材

[ 调试素材](https://nd9cpb0p0g.feishu.cn/docx/BOnodOB0to8No5xvkdechyVOnOg)

