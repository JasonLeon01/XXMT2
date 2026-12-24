creategrid = function(nname, nx, ny)
{
   var _loc1_ = preview.attachMovie(nname,"p" + nx + "_" + ny,preview.getNextHighestDepth());
   _loc1_._x = 16 + (nx - 1) * 32;
   _loc1_._y = 16 + (ny - 1) * 32;
};
clearPreview = function()
{
   i = 0;
   while(i < 11)
   {
      j = 0;
      while(j < 11)
      {
         this.preview["p" + (j + 1) + "_" + (i + 1)].removeMovieClip();
         j++;
      }
      i++;
   }
};
showPreview = function()
{
   var _loc3_ = where + gofloor;
   if(version_count > 0)
   {
      _loc3_ += "_" + current_version;
      left_bg._alpha = 100;
      right_bg._alpha = 100;
      if(current_version == 0 || !checkArrivedVersion(gofloor,0))
      {
         left._alpha = 20;
      }
      else
      {
         left._alpha = 100;
      }
      if(current_version == version_count - 1 || !checkArrivedVersion(gofloor,1))
      {
         right._alpha = 20;
      }
      else
      {
         right._alpha = 100;
      }
   }
   else
   {
      left._alpha = 0;
      right._alpha = 0;
      left_bg._alpha = 0;
      right_bg._alpha = 0;
   }
   var _loc2_ = _root[_loc3_].split("$");
   i = 0;
   while(i < 11)
   {
      j = 0;
      while(j < 11)
      {
         if(gofloor == _root.wf && _root.wtower == where && (_root.wtver == "_" + current_version && version_count > 0 || version_count == 0))
         {
            creategrid(_root.map["p" + (j + 1) + "_" + (i + 1)].maptype,j + 1,i + 1);
         }
         else
         {
            creategrid(_loc2_[i * 11 + j],j + 1,i + 1);
         }
         j++;
      }
      i++;
   }
   if(where == "m")
   {
      if(gofloor <= 1)
      {
         down._alpha = 50;
      }
      else
      {
         down._alpha = 100;
      }
      if(gofloor >= _root.deepestm)
      {
         up._alpha = 50;
      }
      else
      {
         up._alpha = 100;
      }
   }
   else if(where == "r")
   {
      if(gofloor <= _root.deepestr)
      {
         down._alpha = 50;
      }
      else
      {
         down._alpha = 100;
      }
      if(gofloor >= 25)
      {
         up._alpha = 50;
      }
      else
      {
         up._alpha = 100;
      }
   }
   else if(where == "s")
   {
      if(gofloor <= 1)
      {
         down._alpha = 50;
      }
      else
      {
         down._alpha = 100;
      }
      if(gofloor >= _root.deepests)
      {
         up._alpha = 50;
      }
      else
      {
         up._alpha = 100;
      }
   }
   else if(where == "p" || where == "o")
   {
      up._alpha = 50;
      down._alpha = 50;
   }
};
initPreviewVersion = function(f)
{
   if(f == 6)
   {
      if(_root.checkEvent("mapevent",12))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",13))
      {
         current_version = 1;
      }
   }
   else if(f == 7)
   {
      if(_root.checkEvent("mapevent",14))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",15))
      {
         current_version = 1;
      }
   }
   else if(f == 8)
   {
      if(_root.checkEvent("mapevent",16))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",17))
      {
         current_version = 1;
      }
   }
   else if(f == 9)
   {
      if(_root.checkEvent("mapevent",18))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",19))
      {
         current_version = 1;
      }
   }
   else if(f == 21)
   {
      if(_root.checkEvent("mapevent",20))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",21))
      {
         current_version = 1;
      }
   }
   else if(f == 22)
   {
      if(_root.checkEvent("mapevent",22))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",23))
      {
         current_version = 1;
      }
   }
   else if(f == 23)
   {
      if(_root.checkEvent("mapevent",24))
      {
         current_version = 0;
      }
      else if(_root.checkEvent("mapevent",25))
      {
         current_version = 1;
      }
   }
};
checkArrivedVersion = function(f, v)
{
   if(f == 6)
   {
      if(v == 0 && _root.checkEvent("mapevent",12) || v == 1 && _root.checkEvent("mapevent",13))
      {
         return true;
      }
   }
   else if(f == 7)
   {
      if(v == 0 && _root.checkEvent("mapevent",14) || v == 1 && _root.checkEvent("mapevent",15))
      {
         return true;
      }
   }
   else if(f == 8)
   {
      if(v == 0 && _root.checkEvent("mapevent",16) || v == 1 && _root.checkEvent("mapevent",17))
      {
         return true;
      }
   }
   else if(f == 9)
   {
      if(v == 0 && _root.checkEvent("mapevent",18) || v == 1 && _root.checkEvent("mapevent",19))
      {
         return true;
      }
   }
   else if(f == 21)
   {
      if(v == 0 && _root.checkEvent("mapevent",20) || v == 1 && _root.checkEvent("mapevent",21))
      {
         return true;
      }
   }
   else if(f == 22)
   {
      if(v == 0 && _root.checkEvent("mapevent",22) || v == 1 && _root.checkEvent("mapevent",23))
      {
         return true;
      }
   }
   else if(f == 23)
   {
      if(v == 0 && _root.checkEvent("mapevent",24) || v == 1 && _root.checkEvent("mapevent",25))
      {
         return true;
      }
   }
   return false;
};
checkVersion = function()
{
   version_count = 0;
   if(_root[where + gofloor] == undefined)
   {
      while(_root[where + gofloor + "_" + version_count] != undefined)
      {
         version_count++;
      }
      initPreviewVersion(gofloor);
   }
};
downStage = function()
{
   current_version = 0;
   if(where == "m" || where == "s")
   {
      if(gofloor > 1)
      {
         clearPreview();
         _root.sfx.gotoAndPlay("option");
         gofloor--;
         checkVersion();
         showPreview();
      }
   }
   else if(where == "r")
   {
      if(gofloor > _root.deepestr)
      {
         clearPreview();
         _root.sfx.gotoAndPlay("option");
         gofloor--;
         checkVersion();
         showPreview();
      }
   }
};
upStage = function()
{
   current_ver = 0;
   if(where == "m")
   {
      if(gofloor < _root.deepestm)
      {
         clearPreview();
         _root.sfx.gotoAndPlay("option");
         gofloor++;
         checkVersion();
         showPreview();
      }
   }
   else if(where == "r")
   {
      if(gofloor < 25)
      {
         clearPreview();
         _root.sfx.gotoAndPlay("option");
         gofloor++;
         checkVersion();
         showPreview();
      }
   }
   else if(where == "s")
   {
      if(gofloor < _root.deepests)
      {
         clearPreview();
         _root.sfx.gotoAndPlay("option");
         gofloor++;
         showPreview();
      }
   }
};
prevVersion = function()
{
   if(version_count == 0)
   {
      return false;
   }
   if(current_version > 0)
   {
      if(!checkArrivedVersion(gofloor,current_version - 1))
      {
         return false;
      }
      current_version--;
      _root.sfx.gotoAndPlay("option");
      clearPreview();
      showPreview();
   }
};
nextVersion = function()
{
   if(version_count == 0)
   {
      return false;
   }
   if(current_version < version_count - 1)
   {
      if(!checkArrivedVersion(gofloor,current_version + 1))
      {
         return false;
      }
      current_version++;
      clearPreview();
      _root.sfx.gotoAndPlay("option");
      showPreview();
   }
};
where = _root.wtower;
gofloor = _root.wf;
current_version = 0;
version_count = 0;
checkVersion();
if(_root.wtver != "")
{
   current_version = parseInt(_root.wtver.charAt(1));
}
if(where == "p")
{
   where = "o";
   gofloor = 3;
}
showPreview();
preview._width = 120;
preview._height = 120;
mdx = new Array();
mdy = new Array();
mux = new Array();
muy = new Array();
rdx = new Array();
rdy = new Array();
rux = new Array();
ruy = new Array();
sdx = new Array();
sdy = new Array();
sux = new Array();
suy = new Array();
mdx[0] = 6;
mdy[0] = 1;
mux[0] = 6;
muy[0] = 1;
mdx[1] = 2;
mdy[1] = 11;
mux[1] = 6;
muy[1] = 1;
mdx[2] = 1;
mdy[2] = 1;
mux[2] = 2;
muy[2] = 11;
mdx[3] = 11;
mdy[3] = 11;
mux[3] = 1;
muy[3] = 1;
mdx[4] = 4;
mdy[4] = 11;
mux[4] = 11;
muy[4] = 11;
mdx[5] = new Array();
mdy[5] = new Array();
mux[5] = new Array();
muy[5] = new Array();
mdx[5][0] = 4;
mdy[5][0] = 7;
mux[5][0] = 4;
muy[5][0] = 11;
mdx[5][1] = 11;
mdy[5][1] = 1;
mux[5][1] = 11;
muy[5][1] = 1;
mdx[6] = new Array();
mdy[6] = new Array();
mux[6] = new Array();
muy[6] = new Array();
mdx[6][0] = 2;
mdy[6][0] = 4;
mux[6][0] = 4;
muy[6][0] = 7;
mdx[6][1] = 2;
mdy[6][1] = 2;
mux[6][1] = 2;
muy[6][1] = 2;
mdx[7] = new Array();
mdy[7] = new Array();
mux[7] = new Array();
muy[7] = new Array();
mdx[7][0] = 9;
mdy[7][0] = 11;
mux[7][0] = 2;
muy[7][0] = 4;
mdx[7][1] = 1;
mdy[7][1] = 1;
mux[7][1] = 1;
muy[7][1] = 1;
mdx[8] = new Array();
mdy[8] = new Array();
mux[8] = new Array();
muy[8] = new Array();
mdx[8][0] = 5;
mdy[8][0] = 7;
mux[8][0] = 9;
muy[8][0] = 11;
mdx[8][1] = 10;
mdy[8][1] = 1;
mux[8][1] = 10;
muy[8][1] = 1;
mdx[9] = 2;
mdy[9] = 2;
mux[9] = 5;
muy[9] = 7;
mdx[10] = 3;
mdy[10] = 8;
mux[10] = 2;
muy[10] = 2;
mdx[11] = 5;
mdy[11] = 5;
mux[11] = 3;
muy[11] = 8;
mdx[12] = 5;
mdy[12] = 11;
mux[12] = 5;
muy[12] = 5;
mdx[13] = 6;
mdy[13] = 1;
mux[13] = 5;
muy[13] = 11;
mdx[14] = 1;
mdy[14] = 3;
mux[14] = 6;
muy[14] = 1;
mdx[15] = 2;
mdy[15] = 9;
mux[15] = 1;
muy[15] = 3;
mdx[16] = 8;
mdy[16] = 3;
mux[16] = 2;
muy[16] = 9;
mdx[17] = 1;
mdy[17] = 4;
mux[17] = 8;
muy[17] = 3;
mdx[18] = 1;
mdy[18] = 11;
mux[18] = 1;
muy[18] = 4;
mdx[19] = 4;
mdy[19] = 2;
mux[19] = 1;
muy[19] = 11;
mdx[20] = new Array();
mdy[20] = new Array();
mux[20] = new Array();
muy[20] = new Array();
mdx[20][0] = 10;
mdy[20][0] = 10;
mux[20][0] = 4;
muy[20][0] = 2;
mdx[20][1] = 8;
mdy[20][1] = 7;
mux[20][1] = 8;
muy[20][1] = 7;
mdx[21] = new Array();
mdy[21] = new Array();
mux[21] = new Array();
muy[21] = new Array();
mdx[21][0] = 3;
mdy[21][0] = 6;
mux[21][0] = 10;
muy[21][0] = 10;
mdx[21][1] = 2;
mdy[21][1] = 4;
mux[21][1] = 2;
muy[21][1] = 4;
mdx[22] = new Array();
mdy[22] = new Array();
mux[22] = new Array();
muy[22] = new Array();
mdx[22][0] = 6;
mdy[22][0] = 8;
mux[22][0] = 3;
muy[22][0] = 6;
mdx[22][1] = 8;
mdy[22][1] = 8;
mux[22][1] = 8;
muy[22][1] = 8;
mdx[23] = 6;
mdy[23] = 4;
mux[23] = 6;
muy[23] = 8;
mdx[24] = 6;
mdy[24] = 4;
mux[24] = 6;
muy[24] = 4;
rdx[24] = 4;
rdy[24] = 6;
rux[24] = 6;
ruy[24] = 11;
rdx[23] = 1;
rdy[23] = 11;
rux[23] = 4;
ruy[23] = 6;
rdx[22] = 4;
rdy[22] = 11;
rux[22] = 1;
ruy[22] = 11;
rdx[21] = 9;
rdy[21] = 10;
rux[21] = 4;
ruy[21] = 11;
rdx[20] = 2;
rdy[20] = 2;
rux[20] = 9;
ruy[20] = 10;
rdx[19] = 11;
rdy[19] = 10;
rux[19] = 2;
ruy[19] = 2;
rdx[18] = 11;
rdy[18] = 3;
rux[18] = 11;
ruy[18] = 10;
rdx[17] = 7;
rdy[17] = 11;
rux[17] = 11;
ruy[17] = 3;
rdx[16] = 11;
rdy[16] = 11;
rux[16] = 7;
ruy[16] = 11;
rdx[15] = 10;
rdy[15] = 10;
rux[15] = 11;
ruy[15] = 11;
rdx[14] = 11;
rdy[14] = 1;
rux[14] = 10;
ruy[14] = 10;
rdx[13] = 8;
rdy[13] = 4;
rux[13] = 11;
ruy[13] = 1;
rdx[12] = 9;
rdy[12] = 3;
rux[12] = 8;
ruy[12] = 4;
rdx[11] = 2;
rdy[11] = 8;
rux[11] = 9;
ruy[11] = 3;
rdx[10] = 7;
rdy[10] = 1;
rux[10] = 2;
ruy[10] = 8;
rdx[9] = 1;
rdy[9] = 11;
rux[9] = 7;
ruy[9] = 1;
rdx[8] = 1;
rdy[8] = 1;
rux[8] = 1;
ruy[8] = 11;
rdx[7] = 1;
rdy[7] = 11;
rux[7] = 1;
ruy[7] = 1;
rdx[6] = 1;
rdy[6] = 11;
rux[6] = 1;
ruy[6] = 11;
rdx[5] = 2;
rdy[5] = 10;
rux[5] = 11;
ruy[5] = 1;
rdx[4] = 10;
rdy[4] = 2;
rux[4] = 2;
ruy[4] = 10;
rdx[3] = 7;
rdy[3] = 4;
rux[3] = 10;
ruy[3] = 2;
rdx[2] = 5;
rdy[2] = 6;
rux[2] = 7;
ruy[2] = 4;
rdx[1] = 6;
rdy[1] = 9;
rux[1] = 5;
ruy[1] = 6;
rdx[0] = 6;
rdy[0] = 9;
rux[0] = 6;
ruy[0] = 9;
sdx[0] = 1;
sdy[0] = 11;
sux[0] = 1;
suy[0] = 1;
sdx[1] = 1;
sdy[1] = 1;
sux[1] = 1;
suy[1] = 11;
sdx[2] = 1;
sdy[2] = 11;
sux[2] = 1;
suy[2] = 1;
sdx[3] = 1;
sdy[3] = 1;
sux[3] = 1;
suy[3] = 11;
sdx[4] = 1;
sdy[4] = 11;
sux[4] = 1;
suy[4] = 1;
sdx[5] = 1;
sdy[5] = 1;
sux[5] = 1;
suy[5] = 11;
sdx[6] = 1;
sdy[6] = 11;
sux[6] = 1;
suy[6] = 1;
sdx[7] = 1;
sdy[7] = 1;
sux[7] = 1;
suy[7] = 11;
sdx[8] = 1;
sdy[8] = 11;
sux[8] = 1;
suy[8] = 1;
sdx[9] = 1;
sdy[9] = 11;
sux[9] = 1;
suy[9] = 11;
