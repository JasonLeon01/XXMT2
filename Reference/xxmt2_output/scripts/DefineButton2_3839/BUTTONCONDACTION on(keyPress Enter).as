on(keyPress "<Enter>"){
   if(where == "m")
   {
      if(gofloor >= _root.wf)
      {
         if(version_count > 0)
         {
            _root.currx = mux[gofloor - 1][current_version];
            _root.curry = muy[gofloor - 1][current_version];
         }
         else
         {
            _root.currx = mux[gofloor - 1];
            _root.curry = muy[gofloor - 1];
         }
      }
      else if(version_count > 0)
      {
         _root.currx = mdx[gofloor - 1][current_version];
         _root.curry = mdy[gofloor - 1][current_version];
      }
      else
      {
         _root.currx = mdx[gofloor - 1];
         _root.curry = mdy[gofloor - 1];
      }
   }
   else if(where == "r")
   {
      if(gofloor <= _root.wf)
      {
         if(version_count > 0)
         {
            _root.currx = rux[gofloor - 1][current_version];
            _root.curry = ruy[gofloor - 1][current_version];
         }
         else
         {
            _root.currx = rux[gofloor - 1];
            _root.curry = ruy[gofloor - 1];
         }
      }
      else if(version_count > 0)
      {
         _root.currx = rdx[gofloor - 1][current_version];
         _root.curry = rdy[gofloor - 1][current_version];
      }
      else
      {
         _root.currx = rdx[gofloor - 1];
         _root.curry = rdy[gofloor - 1];
      }
   }
   else if(where == "s")
   {
      if(gofloor >= _root.wf)
      {
         _root.currx = sux[gofloor - 1];
         _root.curry = suy[gofloor - 1];
      }
      else
      {
         _root.currx = sdx[gofloor - 1];
         _root.curry = sdy[gofloor - 1];
      }
   }
   if(where == "o")
   {
      _root.currx = 11;
      _root.curry = 3;
      _root.dir = "p";
   }
   else
   {
      _root.dir = "f";
   }
   if(version_count > 0)
   {
      _root.tmpver = current_version;
   }
   else
   {
      _root.tmpver = -1;
   }
   _root.tmpwf = gofloor;
   _root.control = "busy";
   _root.sfx.gotoAndPlay("tele");
   _root.gotoAndPlay("go");
   this.removeMovieClip();
}
