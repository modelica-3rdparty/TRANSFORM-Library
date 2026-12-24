within TRANSFORM.Controls;
model PID_Control2 "PID controller from blocks, without output limits"
  import Modelica.Blocks.Types.Init;
  extends Modelica.Blocks.Interfaces.SVcontrol;
  parameter Boolean directActing = true "= true for y to rise with u_s - u_m, false for y to fall" annotation(Evaluate=true);
  parameter Real k(unit="1")=1 "Controller gain";
  parameter Real yb = 0 "Output bias";
  parameter Real k_s= 1 "Factor on the set point u_s, for example 1/nominal value";
  parameter Real k_m= 1 "Factor on the measurement u_m, for example 1/nominal value";
  parameter SI.Time Ti(
    start=1,
    min=Modelica.Constants.small) = 1 "Integral time, above 0";
  parameter SI.Time Td(min=0, start=0.1) = 0.1
    "Derivative time";
  parameter Modelica.Blocks.Types.Init initType=Modelica.Blocks.Types.Init.NoInit
    "Type of initialization (1: no init, 2: steady state, 3: initial state, 4: initial output)"
    annotation (Evaluate=true, Dialog(group="Initialization"));
  parameter Real xi_start=0 "Start or guess value of integral(e)/Ti, not used with initType = InitialOutput"
    annotation (Dialog(group="Initialization"));
  parameter Real xd_start=0 "Start or guess value of the state of the derivative part, not used with initType = InitialOutput"
    annotation (Dialog(group="Initialization"));
  parameter Real y_start=0 "Start value of the output with initType = InitialOutput" annotation (Dialog(enable=
          initType == Init.SteadyState or initType == Init.InitialOutput, group=
         "Initialization"));
  parameter Boolean derMeas = true "= true for the derivative of the measurement, false of the error" annotation(Evaluate=true);
  parameter Real Nd(min=Modelica.Constants.small) = 10
    "Td per filter time constant, larger is closer to ideal";
  constant SI.Time unitTime=1 "Unit of time that keeps the gains without a unit"  annotation(HideResult=true);
  final parameter Real Kc = k*(if directActing then +1 else -1) "Controller gain with its sign";
  Modelica.Blocks.Math.Gain P(k=Kc) "Proportional part"
    annotation (Placement(transformation(extent={{0,20},{20,40}})));
  Modelica.Blocks.Math.Gain gain_u_s(k=k_s) "Scales the set point"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  Modelica.Blocks.Math.Gain gain_u_m(k=k_m) "Scales the measurement" annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,-78})));
  Modelica.Blocks.Math.Sum  add(nin=4, k={1,1,Kc,Kc}) "Adds the parts and the bias"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Modelica.Blocks.Sources.Constant null_bias(k=yb) "Output bias"
    annotation (Placement(transformation(extent={{20,70},{40,90}})));
  Modelica.Blocks.Math.Add error(k2=-1) "Control error"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Continuous.Integrator I(
    k=unitTime/Ti,
    y_start=xi_start,
    initType=if initType == Init.InitialOutput then Init.NoInit else initType)
    "Integral part before the gain"
    annotation (Placement(transformation(extent={{0,-10},{20,10}})));
  Modelica.Blocks.Continuous.Derivative D(
    T=max([Td/Nd,100*Modelica.Constants.eps]),
    x_start=xd_start,
    initType=if initType == Init.InitialOutput then Init.SteadyState else initType,
    k=if derMeas then -Td/unitTime else Td/unitTime)
                                            "Derivative part before the gain"
    annotation (Placement(transformation(extent={{0,-40},{20,-20}})));
initial equation
  if initType==Init.InitialOutput then
     y = y_start;
  end if;
equation
  if derMeas then
    connect(D.u,gain_u_m.y);
  else
    connect(D.u,error.y);
  end if;
  connect(u_s, gain_u_s.u)
    annotation (Line(points={{-120,0},{-92,0}}, color={0,0,127}));
  connect(gain_u_m.u, u_m)
    annotation (Line(points={{0,-90},{0,-120}}, color={0,0,127}));
  connect(gain_u_m.y, error.u2) annotation (Line(points={{0,-67},{0,-60},{-50,-60},
          {-50,-6},{-42,-6}}, color={0,0,127}));
  connect(gain_u_s.y, error.u1) annotation (Line(points={{-69,0},{-50,0},{-50,6},
          {-42,6}}, color={0,0,127}));
  connect(error.y, P.u)
    annotation (Line(points={{-19,0},{-10,0},{-10,30},{-2,30}},
                                              color={0,0,127}));
  connect(add.y, y) annotation (Line(points={{81,0},{110,0}}, color={0,0,127}));
  connect(I.u, error.y) annotation (Line(points={{-2,0},{-19,0}},
        color={0,0,127}));
  connect(null_bias.y, add.u[1]) annotation (Line(points={{41,80},{50,80},{50,-1.5},
          {58,-1.5}}, color={0,0,127}));
  connect(P.y, add.u[2]) annotation (Line(points={{21,30},{40,30},{40,-0.5},{58,
          -0.5}}, color={0,0,127}));
  connect(I.y, add.u[3]) annotation (Line(points={{21,0},{40,0},{40,0.5},{58,0.5}},
        color={0,0,127}));
  connect(D.y, add.u[4]) annotation (Line(points={{21,-30},{40,-30},{40,1.5},{58,
          1.5}}, color={0,0,127}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false), graphics={Text(
          extent={{-20,-28},{-10,-32}},
          textColor={0,0,0},
          textString="Connection based
on user selection")}),
    Documentation(info="<html>
<p>PID controller built from blocks, without limits on the output and without anti-windup compensation; <a href=\"modelica://TRANSFORM.Controls.LimPID\">LimPID</a> has both.</p>
<p>With <code>initType = InitialOutput</code> the output starts at <code>y_start</code>, 0 by default, the derivative part starts at 0 and the integral part follows from both: <code>xi_start</code> and <code>xd_start</code> are not used.</p>
</html>"));
end PID_Control2;
