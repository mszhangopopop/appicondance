# AppiconDance

SpringBoard 主屏特效合集：主屏列队舞动、摇晃打篮球与主屏圣诞树。

- 开启“主屏图标浮动”后，主屏与 Dock 图标持续波浪列队舞动。
- 摇晃手机后主屏图标拼成打篮球动画，再摇一次回到原位。
- 主屏空白处双指长按开始圣诞树（图标拼成自转 3D 圣诞树，带星星、彩灯、飘雪和烟花），单击停止，长按打开圣诞主题设置面板。

最低 iOS 15.0

## 编译

需要 Theos

    make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless

roothide 需要 roothide 版 Theos：

    make package FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=roothide
