function updateUI()
{
   if(fb_info.data.access_token != undefined)
   {
      shareTxt.text = _root.fbShareInfo.msg;
      access_token = fb_info.data.access_token;
      fb_id = fb_info.data.fb_id;
      fb_name = fb_info.data.fb_name;
      profile_pic.showPP(fb_id);
      logged_msg.text = "你已连接为 \"" + fb_name + "\"";
      unlink_action._visible = true;
   }
   else
   {
      logged_msg.text = "尚未连接至Facebook";
      access_token = "";
      fb_id = "";
      fb_name = "";
      profile_pic.showNoPP();
      unlink_action._visible = false;
   }
}
function auth()
{
   var _loc2_ = new LoadVars();
   _loc2_.onData = function(resp)
   {
      var _loc2_ = _root.decodeResult(resp);
      if(_loc2_.rs == "true")
      {
         if(waiting != -1)
         {
            clearInterval(waiting);
            waiting = -1;
         }
         fb_info.data.access_token = _loc2_.access_token;
         fb_info.data.fb_id = _loc2_.fb_id;
         fb_info.data.fb_name = _loc2_.fb_name;
         updateUI();
         gotoAndStop("choice1");
      }
      else if(_loc2_.rs == "false")
      {
         if(waiting == -1)
         {
            waiting = setInterval(auth,5000);
         }
      }
      else
      {
         if(waiting != -1)
         {
            clearInterval(waiting);
            waiting = -1;
         }
         welcome = "错误出现了！！不可能的！一会儿后你再试试看！";
         option1 = "马上重试！";
         option2 = "稍后再说";
         gotoAndStop("choice1");
      }
   };
   _loc2_.flash_submit = true;
   if(is_init)
   {
      is_init = false;
      _loc2_.init = true;
   }
   _loc2_.sendAndLoad("fb_mt/fb-token.php",_loc2_,"POST");
}
function share()
{
   var _loc3_ = new LoadVars();
   _loc3_.onData = function(resp)
   {
      var _loc2_ = _root.decodeResult(resp);
      welcome = resp;
      if(_loc2_.rs == "true")
      {
         _root.getAchievement("nachieve",24);
         welcome = "已经分享了啰～";
         option1 = "再分享？";
         option2 = "谢谢！";
         gotoAndStop("choice2");
      }
      else
      {
         welcome = "分享不能啊！！你再试试看？！";
         option1 = "马上重试！";
         option2 = "稍后再试";
         gotoAndStop("choice1");
      }
   };
   _loc3_.flash_submit = true;
   _loc3_.access_token = access_token;
   _loc3_.msg = shareTxt.text;
   _loc3_.link = _root.fbShareInfo.link;
   _loc3_.linkcaption = "Lv:" + _root.machar.mylv + " - HP:" + _root.machar.myhp + " - ATK:" + _root.machar.myatk + " - DEF:" + _root.machar.mydef;
   _loc3_.linkname = _root.fbShareInfo.linkname;
   var _loc4_ = "已习得剑技: ";
   var _loc5_ = "已习得防御术: ";
   var _loc2_ = 0;
   while(_loc2_ < 5)
   {
      if(_root.shield[_loc2_] > 0)
      {
         _loc5_ += " [" + _root.shname[_loc2_] + "] ";
      }
      if(_root.sword[_loc2_] > 0)
      {
         _loc4_ += " [" + _root.swname[_loc2_] + "] ";
      }
      _loc2_ = _loc2_ + 1;
   }
   _loc3_.description = _loc4_ + "; " + _loc5_ + ";";
   _loc3_.picture = _root.fbShareInfo.picture;
   _loc3_.sendAndLoad("fb_mt/fb-share.php",_loc3_,"POST");
}
function resetToken()
{
   var _loc2_ = new LoadVars();
   _loc2_.onData = function(resp)
   {
      var _loc2_ = _root.decodeResult(resp);
      if(_loc2_.rs == "true")
      {
         fb_info.data.access_token = undefined;
         fb_info.data.fb_id = undefined;
         fb_info.data.fb_name = undefined;
         fb_info.data.flush();
         updateUI();
      }
   };
   unlink_action._visible = false;
   _loc2_.flash_submit = true;
   _loc2_.sendAndLoad("fb_mt/fb-unlink.php",_loc2_,"POST");
}
var fb_info = SharedObject.getLocal("facebook_info");
var access_token = "";
var fb_id = "";
var fb_name = "";
var waiting = -1;
var is_init = false;
var authDialog = "http://www.facebook.com/dialog/oauth?client_id=" + _root.fbClientId + "&redirect_uri=" + _root.URLencode("http://www.maaak.net/fb_mt/fb-result.php") + "&scope=" + _root.URLencode("publish_stream,offline_access");
_root.control = "busy";
option1 = "立即分享！";
option2 = "等会再说";
if(_root.fbShareInfo.msg == undefined)
{
   shareTxt.text = "";
}
else
{
   shareTxt.text = _root.fbShareInfo.msg;
}
shareTxt.onSetFocus = function()
{
   _root.controlBtn._visible = false;
};
shareTxt.onKillFocus = function()
{
   _root.controlBtn._visible = true;
};
updateUI();
