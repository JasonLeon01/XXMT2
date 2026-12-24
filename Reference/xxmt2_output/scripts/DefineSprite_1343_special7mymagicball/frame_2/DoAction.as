this._x -= speed;
ball = _parent.getMonFirstBall();
if(this._x < ball.px)
{
   if(ball.which.balltype == balltype)
   {
      ball.which.die = true;
   }
   if(ball.which === _parent.monster)
   {
      _parent.checkHit(balltype);
   }
   gotoAndStop("dis");
   play();
}
