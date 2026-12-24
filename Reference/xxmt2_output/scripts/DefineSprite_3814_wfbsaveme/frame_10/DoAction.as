_root.control = "busy";
welcome = "正在分享至Facebook，请稍候...";
if(_root.savemetoken != "")
{
   share();
}
else
{
   welcome = "你还没有申请救助呢！";
   gotoAndStop("option4");
}
