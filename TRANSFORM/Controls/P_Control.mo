within TRANSFORM.Controls;
model P_Control "Proportional controller: y = yb + Kc*e"
  extends Modelica.Blocks.Interfaces.SVcontrol;
  parameter Boolean directActing = true "= true for y to rise with u_s - u_m, false for y to fall" annotation(Evaluate=true);
  parameter Real k(unit="1")=1 "Controller gain";
  parameter Real yb = 0 "Output bias";
  parameter Real k_s= 1 "Factor on the set point u_s, for example 1/nominal value";
  parameter Real k_m= 1 "Factor on the measurement u_m, for example 1/nominal value";
  Real Kc = k*(if directActing then +1 else -1) "Controller gain with its sign";
  Real e = k_s*u_s-k_m*u_m "Control error with k_s and k_m";
equation
  y = yb + Kc*e;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Proportional controller whose output has no limits; <a href=\"modelica://TRANSFORM.Controls.LimPID\">LimPID</a> limits it. <a href=\"modelica://TRANSFORM.Controls.P_Control2\">P_Control2</a> gives the same output and is built from blocks.</p>
</html>"));
end P_Control;
