showSuccess = function(id)
{
   _parent.successDialog.rank_id = id;
   _parent.successDialog._visible = true;
};
showFail = function(msg)
{
   _parent.failDialog._visible = true;
};
myhp.text = _root.record.char_myhp;
myatk.text = _root.record.char_myatk;
mydef.text = _root.record.char_mydef;
submitting = false;
