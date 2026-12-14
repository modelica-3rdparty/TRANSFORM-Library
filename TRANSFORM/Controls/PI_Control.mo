within TRANSFORM.Controls;
block PI_Control "PI controller: y = yb + Kc*e + Kc/Ti*integral(e)"
  import Modelica.Blocks.Types.Init;
  extends Modelica.Blocks.Interfaces.SVcontrol;
  parameter Real k(unit="1") = 1 "Controller gain";
  parameter SI.Time Ti(
    start=1,
    min=Modelica.Constants.small) = 1 "Integral time, above 0";
  parameter Modelica.Blocks.Types.Init initType=Modelica.Blocks.Types.Init.NoInit
    "Type of initialization (1: no init, 2: steady state, 3: initial state, 4: initial output)"
    annotation (Evaluate=true, Dialog(group="Initialization"));
  parameter Real yb=0 "Output bias";
  parameter Real k_s=1 "Factor on the set point u_s, for example 1/nominal value";
  parameter Real k_m=1 "Factor on the measurement u_m, for example 1/nominal value";
  parameter Boolean directActing=true "= true for y to rise with u_s - u_m, false for y to fall"
    annotation (Evaluate=true);
  parameter Real x_start=0 "Start or guess value of the integral of e"
    annotation (Dialog(group="Initialization"));
  parameter Real y_start=0 "Start value of the output with initType = InitialOutput" annotation (Dialog(enable=
          initType == Init.SteadyState or initType == Init.InitialOutput, group=
         "Initialization"));
  Real x(start=x_start) "Integral of the control error";
  Real Kc=k*(if directActing then +1 else -1) "Controller gain with its sign";
  Real e=k_s*u_s - k_m*u_m "Control error with k_s and k_m";
initial equation
  if initType == Init.SteadyState then
    der(x) = 0;
  elseif initType == Init.InitialState then
    x = x_start;
  elseif initType == Init.InitialOutput then
    y = y_start;
  end if;
equation
  der(x) = e;
  y = yb + Kc*e + Kc/Ti*x;
  annotation (
    defaultComponentName="PI",
    Documentation(info="<html>
<p>PI controller without limits on the output and without anti-windup compensation; <a href=\"modelica://TRANSFORM.Controls.LimPID\">LimPID</a> has both. <a href=\"modelica://TRANSFORM.Controls.PI_Control2\">PI_Control2</a> is the same controller built from blocks.</p>
<ul>
<li>The state <code>x</code> is the plain time integral of the control error, while that of <code>PI_Control2</code> is already divided by <code>Ti</code>: <code>xi_start</code> there corresponds to <code>x_start/Ti</code> here.</li>
<li>A steady state start needs a control error of zero at the start, which other start values can contradict; see <a href=\"modelica://Modelica.Blocks.Continuous\">Modelica.Blocks.Continuous</a>.</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={
        Line(points={{-80,78},{-80,-90}}, color={192,192,192}),
        Polygon(
          points={{-80,90},{-88,68},{-72,68},{-80,90}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-90,-80},{82,-80}}, color={192,192,192}),
        Polygon(
          points={{90,-80},{68,-72},{68,-88},{90,-80}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-80.0,-80.0},{-80.0,-20.0},{60.0,80.0}}, color={0,0,127}),
        Text(
          extent={{0,6},{60,-56}},
          textColor={192,192,192},
          textString="PI"),
        Text(
          extent={{-150,-150},{150,-110}},
          textColor={0,0,0},
          textString="T=%T")}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}})));
end PI_Control;
