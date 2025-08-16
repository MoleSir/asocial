# Spec

## 项目概述

随着信息技术的快速发展，脸盲症（面部识别困难）已成为影响社交能力的一大障碍。本课题旨在设计和实现一个社交关系管理系统，最终目标是将该系统小型化并开发出安卓手机应用程序，帮助脸盲患者有效管理社交人员信息，提高其社交能力。本系统的主要功能包括：首次见面时，用户可以通过照片和声频信息新建人物条目，内容包含姓名、单位、首次见面的时间、地点及相关事件。这些信息将通过联网自动获取、音频识别技术填充，或由用户手动输入，从而形成一个动态数据库。在数据库的建立过程中，将应用图像处理和语音识别技术，确保数据采集的精准性与高效性。在后续使用中，用户在第二次或第n次见面时，系统可以通过实时视频、照片和音频识别，自动搜索并提供相应人物信息，提醒用户所需的社交信息。同时，系统将更新人物条目，记录见面的地点、时间和事件。这一动态管理功能将大幅提升社交互动的流畅性，使用户在社交场合中更加自信。系统实现中将面临多项技术难点。比如如何进行云端和终端的任务分配与管理，在终端设备上如何对图像和音频进行高效处理与实时识别等。



## 功能定义

- 拍照/上传图片，识别图中所有人脸：
    - 对没有记录过的，可选得创建新条目
    - 对记录过的，展示其信息
- 录制音频，识别声纹
    - 对没有记录过的，可选得创建新条目
    - 对记录过的，展示其信息
- 人物管理
    - 列出所有人物条目，可以查看和编辑内容
    - 人物的信息包含：姓名、单位、首次见面的时间、地点及相关事件



## 接口

三个核心模块：声纹模型、人脸模型、数据库管理，需要提供定义良好接口。都设计为 `class`

### 声纹模型

- 模型初始化
- 模型推导：输入麦克风得到的 PCM 数据，可以得到声纹向量

经过调研，`flutter_sound` 是一个录音常用的插件，可以得到 `Uint8List` 的声音数据，通过简单的解码处理可以得到 `List<double>`，作为声纹模型的输入：

````dart
class VoiceRecognizer {
  	/// 单例模式：程序中每个使用 VoiceRecognizer() 创建的对象都是同一个
    VoiceRecognizer._internal();
    static final VoiceRecognizer _instance = VoiceRecognizer._internal();
    factory VoiceRecognizer() => _instance;
   	
    /// 初始化函数
    Future<void> init() async;
    /// 声纹路识别
    List<double> processPCMs(List<double> pcm);
}
````

### 人脸模型

- 模型初始化
- 模型推导：输入照片（照片格式TODO），得到一组人脸的特征向量

经过调研，推荐使用 `camera` 插件，而 `camera` 插件可以得到 `XFile` 文件，同时另一个图片选择插件 `image_picker` 也可以返回 `XFile`，并且 `XFile` 可以轻松转为 `image` 插件的 `Image`（用于图片的裁剪等操作）以及 `google_mlkit_face_detection` 的 `InputImage`（用于人脸识别）。所以使用 `XFile` 作为人脸模型的输入是不错的选择：

```dart
class FaceRecognizer {
    /// 单例模式：程序中每个使用 FaceRecognizer() 创建的对象都是同一个
    FaceRecognizer._internal();
    static final FaceRecognizer _instance = FaceRecognizer._internal();
    factory FaceRecognizer() => _instance;
    
    /// 初始化函数
    Future<void> init() async;
    /// 声纹路识别
    Future<List<FaceEmbedding>> processImage(XFile picture) async；
}

class FaceEmbedding {
    /// 识别到的子图
    final img.Image face;
    /// 人脸特征向量
    final List<double> embedding;

    FaceEmbedding({
        required this.face,
        required this.embedding,
    });
}
```

### 数据库

- 数据库初始化
- 获取所有人物信息：返回所有的人物 id 和信息、人脸向量（如果存在）、声纹向量（如果存在）
- 查询声纹数据库：输入声纹向量，返回最匹配的人物 id 或者返回 `null` 表示没有找到匹配人物
- 查询人脸数据库：输入人脸向量，返回最匹配的人物 id 或者返回 `null` 表示没有找到匹配人物
- 查询人物：输入人物 id，返回此人物信息
- 插入人物：输入人物 id、人物信息、人脸向量（如果通过照片）、声纹向量（如果通过录音），增加一个新人物（id 已经存在就复写）
- 删除人物：输入人物 id，把此人物从数据库删除，包含个人信息、人脸向量（如果有）、声纹向量（如果有）
- 申请新 id：输出新的 id

````dart
class PersonInfo {
  final int id;
  final String? name;
  final String? company;
  final String? firstMeetTime;
  final String? firstMeetPlace;
  final String? events;
}

class Person {
  PersonInfo info;
  List<double>? faceVector;
  List<double>? voiceVector;
}

class SocialDatabase {
    /// 单例模式：程序中每个使用 VoiceRecognizer() 创建的对象都是同一个
    static final SocialDatabase _instance = SocialDatabase._internal();
    factory SocialDatabase() => _instance;
    SocialDatabase._internal();

    /// 数据库初始化
    Future<void> init() async;
    
    /// 获取所有人物信息：返回所有的人物 id 和信息、人脸向量（如果存在）、声纹向量（如果存在）
    Future<List<Person>> loadAllPersons() async;
	
    /// 查询声纹数据库：输入声纹向量，返回最匹配的人物 id 或者返回 `null` 表示没有找到匹配人物
    Future<int?> queryVoice(List<double> voiceVector);
	
    /// 查询人脸数据库：输入人脸向量，返回最匹配的人物 id 或者返回 `null` 表示没有找到匹配人物
    Future<int?> queryFace(List<double> faceVector);
    
    /// 查询人物：输入人物 id，返回此人物信息
    Future<PersonInfo?> getPersonInfo(int id) async;
	
    /// 插入人物：输入人物 id、人物信息、人脸向量（如果通过照片）、声纹向量（如果通过录音），增加一个新人物（id 已经存在就复写）
    Future<void> insertPerson(PersonInfo info, {List<double>? faceVector, List<double>? voiceVector}) async;
	
    /// 删除人物：输入人物 id，把此人物从数据库删除，包含个人信息、人脸向量（如果有）、声纹向量（如果有）
    Future<void> deletePerson(int id) async;
    
    /// 申请新 id：输出新的 id
    Future<int> getNewId() async;
}
````




## APP 使用流程

1. 启动，进入 Welcome page，

    - **调用声纹模型初始化 API**
    - **调用人脸模型初始化 API** 
    - **调用数据库初始化 API**
    - **调用返回所有的人物 id 和信息 API**：用来初始化 Profile 界面

2. 完成后，进入一个带有三个 Pages 的导航 weight：Camera、Mic 和 Profile，分别对应三个功能定义

    - Camera：支持拍照、上传图片

        1. **调用人脸模型推导 API**，获得一组人脸的特征向量

        2. 对每个向量，**调用查询人脸数据库 API**，判断人物是否存在：

            - 对已经存在的人物，显示信息

            - 对不存在的人物，先保存下特征向量，可以让用户选择删除或者新建条目

                如果用于选择新建：

                1. **调用申请新 id API**，得到 id，弹出输入信息的窗口
                2. 输入完毕后，**调用插入人物 API**

    - Mic：支持录音得到 PCM 数据

        1. **调用声纹模型推导 API**，获得一个声纹特征向量

        2. **调用查询声纹数据库 API**，判断人物是否存在：

            - 对已经存在的人物，显示信息

            - 对不存在的人物，先保存下特征向量，可以让用户选择删除或者新建条目

                如果用于选择新建：

                1. **调用申请新 id API**，得到 id，弹出输入信息的窗口
                2. 输入完毕后，**调用插入人物 API**

    - Profile：软件初始化会从数据库加载信息到内存显示所有条目。每次有新人物都要（利用 Notifier）更新这个界面

        - 支持点击每个人物条目，弹出信息框，支持编辑和修改。

            - 修改将**调用插入人物 API**

            - 删除将**调用删除人物 API**

        - 如果人物是从人脸/录音获取，那么其声纹/人脸特征向量会缺失，支持在 Profile 条目中补充

            - 比如对缺少人脸的，条目中有一个摄像头 Button，
                1. 点击后可以拍照或者上传照片
                2. 调用 **调用人脸模型推导 API**，得到特征向量
                3. **调用插入人物 API** 完善信息
            - 比如对缺少声纹的，条目中有一个声音 Button
                1. 点击后可以开始录音
                2. 得到 PCM，**调用声纹模型推导 API**，获得特征向量
                3. **调用插入人物 API** 完善信息
            - 如果都不缺，就没有人物多余的 Button

            也可以对已经存在的特征向量进行修改，流程也是一样的

            

            

