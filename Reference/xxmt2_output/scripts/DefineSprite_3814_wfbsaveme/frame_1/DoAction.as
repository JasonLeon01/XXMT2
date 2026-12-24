function updateUI()
{
   if(fb_info.data.access_token != undefined)
   {
      if(fb_id != fb_info.data.fb_id)
      {
         access_token = fb_info.data.access_token;
         fb_name = fb_info.data.fb_name;
         fb_id = fb_info.data.fb_id;
         profile_pic.showPP(fb_id);
      }
      logged_msg.text = "你已连接为 \"" + fb_name + "\"";
   }
   else
   {
      logged_msg.text = "尚未连接至Facebook";
      access_token = "";
      fb_id = "";
      fb_name = "";
      profile_pic.showNoPP();
   }
   if(_root.savemetoken != "")
   {
      helping_icon._visible = true;
   }
   else
   {
      helping_icon._visible = false;
   }
   remainTxt = "你还有 " + _root.savemetimes + " 次救助机会";
}
function auth()
{
   var _loc3_ = new LoadVars();
   _loc3_.onData = function(resp)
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
         welcome = "已成功连接！你现在可以向朋友请求帮助了！";
         gotoAndStop("share");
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
         gotoAndStop("choice1");
      }
   };
   _loc3_.flash_submit = true;
   _loc3_.sendAndLoad("fb_mt/fb-token.php",_loc3_,"POST");
}
function share()
{
   var _loc2_ = new LoadVars();
   _loc2_.onData = function(resp)
   {
      var _loc2_ = _root.decodeResult(resp);
      welcome = resp;
      if(_loc2_.rs == "true")
      {
         _root.getAchievement("nachieve",24);
         welcome = "已经发送救助讯息了啰～";
         gotoAndStop("choice3");
      }
      else
      {
         welcome = "分享不能啊！！你再试试看？！";
         gotoAndStop("choice4");
      }
   };
   _loc2_.flash_submit = true;
   _loc2_.access_token = access_token;
   _loc2_.msg = "我在魔塔中需要救助";
   _loc2_.link = "http://www.maaak.net/mt_helpme.php?token=" + _root.savemetoken;
   _loc2_.linkcaption = "Lv:" + _root.machar.mylv + " - HP:" + _root.machar.myhp + " - ATK:" + _root.machar.myatk + " - DEF:" + _root.machar.mydef;
   _loc2_.linkname = "魔塔2 - 救助";
   _loc2_.description = "帮助你的好友！事不宜迟！";
   _loc2_.picture = "http://www.maaak.net/images/fbshare/help_preview_icon.png";
   _loc2_.sendAndLoad("fb_mt/fb-share.php",_loc2_,"POST");
}
function help()
{
   if(_root.savemetimes == 0)
   {
      return false;
   }
   var _loc2_ = new LoadVars();
   _loc2_.onData = function(resp)
   {
      var _loc2_ = _root.decodeResult(resp);
      welcome = resp;
      if(_loc2_.rs == "true")
      {
         welcome = "成功加到救助名单！现在告诉你的朋友来救你吧！";
         option1 = "立即告诉朋友！";
         _root.savemetoken = _loc2_.verified_token;
         updateUI();
         _root.sfx.gotoAndPlay("ok");
      }
      else
      {
         welcome = "发生了一点问题！！稍看再试试！";
      }
      gotoAndStop("choice1");
   };
   _loc2_.flash_submit = true;
   _loc2_.game_token = _root.token;
   _loc2_.help_token = _root.getToken(4);
   _loc2_.player_id = fb_id;
   _loc2_.player_name = fb_name;
   _loc2_.action = "add";
   _loc2_.sendAndLoad("fb_mt/fb-helpme.php",_loc2_,"POST");
}
function checkStatus()
{
   var _loc2_;
   if(!checking)
   {
      _loc2_ = new LoadVars();
      checking = true;
      _loc2_.onData = function(resp)
      {
         checking = false;
         var _loc2_ = _root.decodeResult(resp);
         if(_loc2_.rs == "true")
         {
            if(_loc2_.help_status == "0")
            {
               welcome = "暂时还未有朋友帮助你呢！再耐心等一等吧。";
               _root.sfx.gotoAndPlay("cancel");
            }
            else if(_loc2_.help_status == "1")
            {
               welcome = "你的朋友 " + _loc2_.helper_name + " 已经帮助了你！What a good friend！恭喜恭喜";
               _root.savemetimes = _root.savemetimes - 1;
               _root.machar.myhp += 1000;
               _root.savemetoken = "";
               _root.sfx.gotoAndPlay("regen");
            }
            else
            {
               welcome = "？？好像之前 " + _loc2_.helper_name + " 已经帮了你一次啊？不要紧，你再发送救助要请试试看。";
               _root.savemetoken = "";
            }
            updateUI();
         }
         else
         {
            welcome = "我好像有一点问题，稍看再试试！";
         }
      };
      _loc2_.flash_submit = true;
      _loc2_.help_token = _root.savemetoken;
      _loc2_.action = "check";
      _loc2_.sendAndLoad("fb_mt/fb-helpme.php",_loc2_,"POST");
   }
}
var fb_info = SharedObject.getLocal("facebook_info");
var access_token = "";
var fb_id = "";
var fb_name = "";
var waiting = -1;
var checking = false;
var authDialog = "http://www.facebook.com/dialog/oauth?client_id=" + _root.fbClientId + "&redirect_uri=" + _root.URLencode("http://www.maaak.net/fb_mt/fb-result.php") + "&scope=" + _root.URLencode("publish_stream,offline_access");
var sendDialog = "http://www.facebook.com/dialog/send?app_id=" + _root.fbClientId + "&name=我在魔塔中需要帮助！！&description=救助中心能使你更顺利地完成冒险！只要通知你的朋友帮助你即可！&display=page&redirect_uri=" + _root.URLencode("http://www.maaak.net/fb_mt/fb-help-result.php");
var requestURL = "";
_root.control = "busy";
welcome = "你好，这里是救助中心，你可以在这里向你Facebook的朋友们要求帮助啊！若救助成功的话你将能回复1000体力，需要帮助吗？";
option1 = "我需要帮助！";
option2 = "查看帮助状态";
option3 = "暂不需要";
option4 = "公开请求救助！";
remainTxt = "你还有 " + _root.savemetimes + " 次救助机会";
updateUI();
