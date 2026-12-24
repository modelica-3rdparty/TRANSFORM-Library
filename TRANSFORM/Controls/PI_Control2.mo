within TRANSFORM.Controls;
model PI_Control2 "PI controller from blocks: y = yb + Kc*(e + integral(e)/Ti)"
  extends Modelica.Blocks.Interfaces.SVcontrol;
  parameter Boolean directActing = true "= true for y to rise with u_s - u_m, false for y to fall" annotation(Evaluate=true);
  parameter Real k(unit="1")=1 "Controller gain";
  parameter Real yb = 0 "Output bias";
  parameter Real k_s= 1 "Factor on the set point u_s, for example 1/nominal value";
  parameter Real k_m= 1 "Factor on the measurement u_m, for example 1/nominal value";
  parameter SI.Time Ti(
    start=1,
    min=Modelica.Constants.small) = 1 "Integral time, above 0";
  parameter Modelica.Blocks.Types.Init initType=Modelica.Blocks.Types.Init.NoInit
    "Type of initialization (1: no init, 2: steady state, 3: initial state, 4: initial output)"
    annotation (Evaluate=true, Dialog(group="Initialization"));
  parameter Real xi_start=0 "Start or guess value of integral(e)/Ti, not used with initType = InitialOutput"
    annotation (Dialog(group="Initialization"));
  parameter Real y_start=0 "Start value of the output with initType = InitialOutput" annotation (Dialog(enable=
          initType == Modelica.Blocks.Types.Init.SteadyState or initType == Modelica.Blocks.Types.Init.InitialOutput, group=
         "Initialization"));
  constant SI.Time unitTime=1 "Unit of time that keeps the gains without a unit"  annotation(HideResult=true);
  final parameter Real Kc = k*(if directActing then +1 else -1) "Controller gain with its sign";
  Modelica.Blocks.Math.Gain P(k=Kc) "Proportional part"
    annotation (Placement(transformation(extent={{2,30},{22,50}})));
  Modelica.Blocks.Math.Gain gain_u_s(k=k_s) "Scales the set point"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  Modelica.Blocks.Math.Gain gain_u_m(k=k_m) "Scales the measurement" annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,-78})));
  Modelica.Blocks.Math.Add3 add "Adds the parts and the bias"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Modelica.Blocks.Sources.Constant null_bias(k=yb) "Output bias"
    annotation (Placement(transformation(extent={{20,70},{40,90}})));
  Modelica.Blocks.Math.Add error(k2=-1) "Control error"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Continuous.Integrator I(
    k=unitTime/Ti,
    y_start=xi_start,
    initType=if initType == Modelica.Blocks.Types.Init.InitialOutput then Modelica.Blocks.Types.Init.NoInit else initType)
    "Integral part before the gain"
    annotation (Placement(transformation(extent={{0,-20},{20,0}})));
  Modelica.Blocks.Math.Gain gain_I(k=Kc) "Gain of the integral part"
    annotation (Placement(transformation(extent={{28,-20},{48,0}})));
initial equation
  if initType == Modelica.Blocks.Types.Init.InitialOutput then
    y = y_start;
  end if;
equation
  connect(u_s, gain_u_s.u)
    annotation (Line(points={{-120,0},{-92,0}}, color={0,0,127}));
  connect(gain_u_m.u, u_m)
    annotation (Line(points={{0,-90},{0,-120}}, color={0,0,127}));
  connect(null_bias.y, add.u1)
    annotation (Line(points={{41,80},{50,80},{50,8},{58,8}}, color={0,0,127}));
  connect(gain_u_m.y, error.u2) annotation (Line(points={{0,-67},{0,-60},{-50,-60},
          {-50,-6},{-42,-6}}, color={0,0,127}));
  connect(gain_u_s.y, error.u1) annotation (Line(points={{-69,0},{-50,0},{-50,6},
          {-42,6}}, color={0,0,127}));
  connect(error.y, P.u)
    annotation (Line(points={{-19,0},{-10,0},{-10,40},{0,40}},
                                              color={0,0,127}));
  connect(add.y, y) annotation (Line(points={{81,0},{110,0}}, color={0,0,127}));
  connect(I.y, gain_I.u)
    annotation (Line(points={{21,-10},{26,-10}},
                                               color={0,0,127}));
  connect(I.u, error.y) annotation (Line(points={{-2,-10},{-10,-10},{-10,0},{-19,
          0}},
        color={0,0,127}));
  connect(gain_I.y, add.u3) annotation (Line(points={{49,-10},{52,-10},{52,-8},{
          58,-8}}, color={0,0,127}));
  connect(P.y, add.u2)
    annotation (Line(points={{23,40},{48,40},{48,0},{58,0}}, color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>PI controller built from blocks, without limits on the output and without anti-windup compensation; <a href=\"modelica://TRANSFORM.Controls.LimPID\">LimPID</a> has both.</p>
<p>With <code>initType = InitialOutput</code> the output starts at <code>y_start</code>, 0 by default, and the integral part follows from it: <code>xi_start</code> is not used. To start from <code>xi_start</code>, use <code>InitialState</code>.</p>
</html>"));
end PI_Control2;
