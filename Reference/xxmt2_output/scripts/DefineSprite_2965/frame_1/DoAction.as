offset = 1;
if(_parent.a_type == "g")
{
   offset++;
}
else if(_parent.a_type == "n")
{
   offset += _root.gachievement.length + 1;
}
else if(_parent.a_type == "b")
{
   offset += _root.gachievement.length + _root.nachievement.length + 1;
}
gotoAndStop(offset + parseInt(_parent.a_index));
