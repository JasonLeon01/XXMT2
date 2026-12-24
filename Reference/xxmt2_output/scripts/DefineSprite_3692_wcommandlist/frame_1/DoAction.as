clist = "Enter = 确定\n↑↓←→ = 控制角色移动/选择对象\ns = 音乐开关\nr = 重新开始\n[ = 保存进度\n] = 加载进度\nq = 彻退(战斗中使用)\na = 查看成就\nt = 随意门\nd = 查看怪物能力\n{ = 快速储存(数据5)\n} = 快速读取(数据5)\n";
if(_root.checkEvent("itemlist",1))
{
   clist += "f = 飞行\n";
}
if(_root.sword[0] > 0)
{
   clist += "w = 剑技装备\n";
}
if(_root.shield[0] > 0)
{
   clist += "h = 防御术装备\n";
}
if(_root.checkEvent("itemlist",0))
{
   clist += "d+d = 查看详细分析\n";
}
if(_root.checkEvent("itemlist",9))
{
   clist += "g = 启动体力转换器\n";
}
if(_root.checkEvent("itemlist",3))
{
   clist += "b = 查看道具袋\n";
}
if(_root.checkEvent("itemlist",6) && _root.checkEvent("itemlist",7) && _root.checkEvent("itemlist",8))
{
   clist += "数字键1, 2, 3 = 用于特殊战斗\n";
}
