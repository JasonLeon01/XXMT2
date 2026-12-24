onEnterFrame = function()
{
   fps = int(1000 / (getTimer() - pasttime));
   pasttime = getTimer();
};
