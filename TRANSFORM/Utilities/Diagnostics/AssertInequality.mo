within TRANSFORM.Utilities.Diagnostics;
block AssertInequality "Stops the run when u1 is not larger than u2"
  extends BaseClasses.PartialInputCheck(message = "u1 is not larger than u2 - threshold",
     threshold = 0);
equation
  if noEvent(time > t0) then
    assert(noEvent(u1 > u2 -threshold),  message + "\n"
      + "  time       = " + String(time) + "\n"
      + "  u1         = " + String(u1) + "\n"
      + "  u2         = " + String(u2) + "\n"
      + "  abs(u1-u2) = " + String(abs(u1-u2)) + "\n"
      + "  threshold  = " + String(threshold));
  end if;
annotation (
defaultComponentName="check",
Documentation(
info="<html>
<p>Stops the simulation unless <code>u1 &gt; u2 - threshold</code>. With <code>threshold = 0</code> equal inputs also stop it.</p>
</html>",
revisions="<html>
</html>"),
    Icon(graphics={
               Text(
          extent={{-100,20},{100,-20}},
          textColor={0,0,0},
          textString="u1 > u2 ?")}));
end AssertInequality;
