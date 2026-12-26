within TRANSFORM.Controls;
block LimPID
  "P, PI, PD or PID controller with limits, feed forward and reset"
  import InitPID =
         Modelica.Blocks.Types.Init;
  import Modelica.Blocks.Types.Init;
  import Modelica.Blocks.Types.SimpleController;
  extends Modelica.Blocks.Interfaces.SVcontrol;
  output Real controlError = u_s - u_m
    "Control error u_s - u_m, without k_s and k_m";
  parameter SimpleController controllerType=
         SimpleController.PID "Type of controller";
  parameter Boolean with_FF=false "= true to add the feed forward input u_ff"
    annotation (Evaluate=true);
  parameter Boolean derMeas = true "= true for the derivative of u_m only, false with wd*u_s" annotation(Evaluate=true,Dialog(enable=controllerType==SimpleController.PD or
                                controllerType==SimpleController.PID));
  parameter Real k = 1 "Gain, negative if a larger y lowers the measurement" annotation(Dialog(group="Parameters: Tuning Controls"));
  parameter SI.Time Ti(min=Modelica.Constants.small)=0.5
    "Integral time" annotation (Dialog(group="Parameters: Tuning Controls",enable=
          controllerType == SimpleController.PI or
          controllerType == SimpleController.PID));
  parameter SI.Time Td(min=0)=0.1 "Derivative time"
    annotation (Dialog(group="Parameters: Tuning Controls",enable=controllerType == SimpleController.PD
           or controllerType == SimpleController.PID));
  parameter Real yb = 0 "Output bias, added to the controller output";
  parameter Real k_s= 1 "Factor on the set point u_s, for example 1/nominal value";
  parameter Real k_m= 1 "Factor on the measurement u_m, for example 1/nominal value";
  parameter Real k_ff= 1 "Factor on the feed forward signal u_ff" annotation(Dialog(enable=with_FF));
  parameter Real yMax(start=1)=Modelica.Constants.inf "Upper limit of output";
  parameter Real yMin=-yMax "Lower limit of output";
  parameter Real wp(min=0) = 1
    "Set point weight in the proportional part (0..1)" annotation(Dialog(group="Parameters: Tuning Controls"));
  parameter Real wd(min=0) = 0 "Set point weight in the derivative part (0..1)"
       annotation(Dialog(group="Parameters: Tuning Controls",enable=controllerType==SimpleController.PD or
                                controllerType==SimpleController.PID));
  parameter Real Ni(min=100*Modelica.Constants.eps) = 0.9
    "Anti-windup time constant as a fraction of Ti"
     annotation(Dialog(group="Parameters: Tuning Controls",enable=controllerType==SimpleController.PI or
                              controllerType==SimpleController.PID));
  parameter Real Nd(min=100*Modelica.Constants.eps) = 10
    "Td per filter time constant, larger is closer to ideal"
       annotation(Dialog(group="Parameters: Tuning Controls",enable=controllerType==SimpleController.PD or
                                controllerType==SimpleController.PID));
  // Initialization
  parameter .Modelica.Blocks.Types.Init initType=.Modelica.Blocks.Types.Init.NoInit
    "Type of initialization (1: no init, 2: steady state, 3: initial state, 4: initial output)"
    annotation (Evaluate=true, Dialog(tab="Initialization"));
  parameter Real xi_start=0
    "Start or guess value of the integrator output (= state)"
    annotation (Dialog(tab="Initialization",
                enable=controllerType==SimpleController.PI or
                       controllerType==SimpleController.PID));
  parameter Real xd_start=0
    "Start value of the state of the derivative part; with NoInit, 0 = start without a derivative part"
    annotation (Dialog(tab="Initialization",
                         enable=controllerType==SimpleController.PD or
                                controllerType==SimpleController.PID));
  parameter Real y_start=0 "Start value of the output with initType = InitialOutput"
    annotation(Dialog(enable=initType == .Modelica.Blocks.Types.Init.InitialOutput,    tab=
          "Initialization"));
  parameter Boolean strict=false "= true, if strict limits with noEvent(..)"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="Advanced"));
  parameter TRANSFORM.Types.Reset reset = TRANSFORM.Types.Reset.Disabled
    "Choice of the value after a reset, or no reset"
    annotation(Evaluate=true, Dialog(group="Integrator reset"));
  parameter Real y_reset=xi_start
    "Reset value (reset = Parameter) before yb and u_ff are added"
    annotation(Dialog(enable=reset == TRANSFORM.Types.Reset.Parameter,
                      group="Integrator reset"));
  Modelica.Blocks.Interfaces.BooleanInput trigger
    if reset <> TRANSFORM.Types.Reset.Disabled
    "Resets the controller when it becomes true"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}},
        rotation=90,
        origin={-80,-120})));
  Modelica.Blocks.Interfaces.RealInput y_reset_in
    if reset == TRANSFORM.Types.Reset.Input
    "Reset value (reset = Input) before yb and u_ff are added"
    annotation (Placement(transformation(extent={{-140,-100},{-100,-60}})));
  Modelica.Blocks.Math.Add addP(k1=wp, k2=-1) "Weighted set point minus measurement, proportional part"
    annotation (Placement(transformation(extent={{-70,40},{-50,60}})));
  Modelica.Blocks.Math.Add addD(k1=wd, k2=-1) if with_D "Weighted set point minus measurement, derivative part"
    annotation (Placement(transformation(extent={{-70,-10},{-50,10}})));
  Modelica.Blocks.Math.Gain P(k=1) "Proportional part"
    annotation (Placement(transformation(extent={{-40,40},{-20,60}})));
  Blocks.IntegratorWithReset I(
    k=unitTime/Ti,
    y_start=xi_start,
    initType=if initType == InitPID.SteadyState then Init.SteadyState else
        if initType == InitPID.InitialState or initType == InitPID.InitialState
         then Init.InitialState else Init.NoInit,
    reset=if reset == TRANSFORM.Types.Reset.Disabled then reset else
        TRANSFORM.Types.Reset.Input,
    y_reset=y_reset) if with_I "Integral part"
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
  DerivativeFromInput D(
    startAtInput=initType == InitPID.NoInit,
    k=if derMeas then -Td/unitTime else Td/unitTime,
    T=max([Td/Nd,1.e-14]),
    x_start=xd_start,
    initType=if initType ==InitPID.SteadyState  or initType ==InitPID.InitialOutput
         then Init.SteadyState else if initType ==InitPID.InitialState  then
        Init.InitialState else Init.NoInit) if with_D "Derivative part"
    annotation (Placement(transformation(extent={{-40,-10},{-20,10}})));
  Modelica.Blocks.Math.Gain gainPID(k=k) "Controller gain"
    annotation (Placement(transformation(extent={{24,-10},{44,10}})));
  Modelica.Blocks.Math.Add3 addPID "Sum of the three parts"
    annotation (Placement(transformation(extent={{-4,-10},{16,10}})));
  Modelica.Blocks.Math.Add3 addI(k2=-1) if with_I "Integrator input with anti-windup feedback"
    annotation (Placement(transformation(extent={{-70,-60},{-50,-40}})));
  Modelica.Blocks.Math.Add addSat(k1=+1, k2=-1) if with_I "Limited minus unlimited output" annotation (Placement(
        transformation(
        origin={80,-50},
        extent={{-10,-10},{10,10}},
        rotation=270)));
  Modelica.Blocks.Math.Gain gainTrack(k=1/(k*Ni))  if with_I "Anti-windup feedback gain"
    annotation (Placement(transformation(extent={{40,-80},{20,-60}})));
  Modelica.Blocks.Nonlinear.Limiter limiter(
    uMax=yMax,
    uMin=yMin,
    strict=strict,
    u(start=y_start)) "Output limits"
    annotation (Placement(transformation(extent={{72,-10},{92,10}})));
  Modelica.Blocks.Interfaces.RealInput u_ff if with_FF
    "Feed forward signal" annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=0,
        origin={-120,80}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=0,
        origin={-120,80})));
  Modelica.Blocks.Sources.Constant Fzero(k=0) if not with_FF "Feed forward if not used" annotation (
      Placement(transformation(extent={{25,20},{35,30}}, rotation=0)));
  Modelica.Blocks.Sources.Constant Dzero(k=0) if not with_D "Derivative part if not used" annotation (
      Placement(transformation(extent={{-30,20},{-20,30}}, rotation=0)));
  Modelica.Blocks.Sources.Constant Izero(k=0) if not with_I "Integral part if not used" annotation (
      Placement(transformation(extent={{-30,-30},{-20,-20}},
                                                          rotation=0)));
  Modelica.Blocks.Math.Add3 addFF "Controller output plus feed forward and bias"
    annotation (Placement(transformation(extent={{50,-5},{60,5}})));
  Modelica.Blocks.Math.Gain gain_u_s(k=k_s) "Scales the set point"
    annotation (Placement(transformation(extent={{-96,-6},{-84,6}})));
  Modelica.Blocks.Math.Gain gain_u_m(k=k_m) "Scales the measurement" annotation (Placement(
        transformation(
        extent={{-6,-6},{6,6}},
        rotation=90,
        origin={0,-90})));
  Modelica.Blocks.Logical.Switch switch_derKick if with_D "Selects the input of the derivative part"
    annotation (Placement(transformation(extent={{-66,-30},{-54,-18}})));
  Modelica.Blocks.Sources.BooleanConstant derKick(k=derMeas) if with_D "Value of derMeas as a signal"
    annotation (Placement(transformation(extent={{-98,-30},{-86,-18}})));
  Modelica.Blocks.Sources.Constant null_bias(k=yb) "Output bias"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
protected
  block DerivativeFromInput "Derivative whose filter can start at its input, with an output of 0"
    extends Modelica.Blocks.Continuous.Derivative;
    parameter Boolean startAtInput=false "= true for x = u at the start, unless x_start is given"
      annotation (Evaluate=true);
  initial equation
    // x = u and not der(x) = 0, which says nothing without a derivative time
    if startAtInput then
      x = if abs(x_start) > 0 then x_start else u;
    end if;
  end DerivativeFromInput;
  constant SI.Time unitTime=1  annotation(HideResult=true);
  parameter Boolean with_I = controllerType==SimpleController.PI or
                             controllerType==SimpleController.PID annotation(Evaluate=true, HideResult=true);
  parameter Boolean with_D = controllerType==SimpleController.PD or
                             controllerType==SimpleController.PID annotation(Evaluate=true, HideResult=true);
  Modelica.Blocks.Interfaces.RealInput y_reset_internal
   "Internal connector for controller output reset";
  Modelica.Blocks.Sources.RealExpression intRes(final y=y_reset_internal/k -
        addPID.u1 - addPID.u2)
    if reset <> TRANSFORM.Types.Reset.Disabled
    "Signal source for integrator reset"
    annotation (Placement(transformation(extent={{-90,-100},{-70,-80}})));
public
  Modelica.Blocks.Math.Gain gain_u_ff(k=k_ff) if with_FF "Scales the feed forward signal"
    annotation (Placement(transformation(extent={{-96,74},{-84,86}})));
initial equation
  if initType==InitPID.InitialOutput then
     y = y_start;
  end if;
equation
  assert(yMax >= yMin, "LimPID: Limits must be consistent. However, yMax (=" +
    String(yMax) + ") < yMin (=" + String(yMin) + ")");
  if initType ==InitPID.InitialOutput  and (y_start < yMin or y_start > yMax) then
    Modelica.Utilities.Streams.error("LimPID: Start value y_start (=" + String(
      y_start) + ") is outside of the limits of yMin (=" + String(yMin) +
      ") and yMax (=" + String(yMax) + ")");
  end if;
  // Equations for conditional connectors
  connect(y_reset_in, y_reset_internal);
  if reset <> TRANSFORM.Types.Reset.Input then
    y_reset_internal = y_reset;
  end if;
  connect(addP.y, P.u) annotation (Line(points={{-49,50},{-42,50}}, color={0,
          0,127}));
  connect(addI.y, I.u) annotation (Line(points={{-49,-50},{-42,-50}}, color={
          0,0,127}));
  connect(P.y, addPID.u1) annotation (Line(points={{-19,50},{-10,50},{-10,8},{-6,
          8}},     color={0,0,127}));
  connect(D.y, addPID.u2)
    annotation (Line(points={{-19,0},{-6,0}}, color={0,0,127}));
  connect(I.y, addPID.u3) annotation (Line(points={{-19,-50},{-10,-50},{-10,-8},
          {-6,-8}},     color={0,0,127}));
  connect(addPID.y, gainPID.u)
    annotation (Line(points={{17,0},{22,0}}, color={0,0,127}));
  connect(limiter.y, addSat.u1) annotation (Line(points={{93,0},{96,0},{96,-20},
          {86,-20},{86,-38}},      color={0,0,127}));
  connect(limiter.y, y)
    annotation (Line(points={{93,0},{110,0}}, color={0,0,127}));
  connect(addSat.y, gainTrack.u) annotation (Line(points={{80,-61},{80,-70},{
          42,-70}}, color={0,0,127}));
  connect(gainTrack.y, addI.u3) annotation (Line(points={{19,-70},{-76,-70},{-76,
          -58},{-72,-58}},     color={0,0,127}));
  connect(Dzero.y, addPID.u2) annotation (Line(points={{-19.5,25},{-14,25},{-14,
          0},{-6,0}},     color={0,0,127}));
  connect(gainPID.y, addFF.u2)
    annotation (Line(points={{45,0},{47,0},{47,0},{49,0}},
                                                    color={0,0,127}));
  connect(Fzero.y, addFF.u1) annotation (Line(points={{35.5,25},{44,25},{44,4},{
          49,4}}, color={0,0,127}));
  connect(addFF.y, limiter.u)
    annotation (Line(points={{60.5,0},{64,0},{70,0}}, color={0,0,127}));
  connect(addSat.u2, limiter.u) annotation (Line(points={{74,-38},{74,-20},{64,-20},
          {64,0},{70,0}}, color={0,0,127}));
  connect(Izero.y, addPID.u3) annotation (Line(points={{-19.5,-25},{-14,-25},{
          -14,-50},{-10,-50},{-10,-8},{-6,-8}}, color={0,0,127}));
  connect(u_s, gain_u_s.u)
    annotation (Line(points={{-120,0},{-97.2,0}}, color={0,0,127}));
  connect(gain_u_s.y, addP.u1) annotation (Line(points={{-83.4,0},{-80,0},{-80,56},
          {-72,56}}, color={0,0,127}));
  connect(addD.u1, addP.u1) annotation (Line(points={{-72,6},{-80,6},{-80,56},{-72,
          56}}, color={0,0,127}));
  connect(gain_u_s.y, addI.u1) annotation (Line(points={{-83.4,0},{-80,0},{-80,-42},
          {-72,-42}}, color={0,0,127}));
  connect(gain_u_m.u, u_m)
    annotation (Line(points={{0,-97.2},{0,-120}}, color={0,0,127}));
  connect(gain_u_m.y, addP.u2) annotation (Line(points={{0,-83.4},{0,-80},{-78,-80},
          {-78,44},{-72,44}}, color={0,0,127}));
  connect(addD.u2, addP.u2) annotation (Line(points={{-72,-6},{-78,-6},{-78,44},
          {-72,44}}, color={0,0,127}));
  connect(addI.u2, addP.u2) annotation (Line(points={{-72,-50},{-78,-50},{-78,44},
          {-72,44}}, color={0,0,127}));
  connect(switch_derKick.u1, addP.u2) annotation (Line(points={{-67.2,-19.2},{-78,
          -19.2},{-78,44},{-72,44}}, color={0,0,127}));
  connect(switch_derKick.u3, addD.y) annotation (Line(points={{-67.2,-28.8},{-74,
          -28.8},{-74,-14},{-49,-14},{-49,0}}, color={0,0,127}));
  connect(switch_derKick.y, D.u) annotation (Line(points={{-53.4,-24},{-46,-24},
          {-46,0},{-42,0}}, color={0,0,127}));
  connect(derKick.y, switch_derKick.u2)
    annotation (Line(points={{-85.4,-24},{-67.2,-24}}, color={255,0,255}));
  connect(null_bias.y, addFF.u3) annotation (Line(points={{41,-30},{44,-30},{44,
          -4},{49,-4}}, color={0,0,127}));
  connect(intRes.y, I.y_reset_in) annotation (Line(points={{-69,-90},{-46,-90},{
          -46,-58},{-42,-58}}, color={0,0,127}));
  connect(trigger, I.trigger) annotation (Line(points={{-80,-120},{-80,-96},{-30,
          -96},{-30,-62}}, color={255,0,255}));
  connect(u_ff, gain_u_ff.u)
    annotation (Line(points={{-120,80},{-97.2,80}}, color={0,0,127}));
  connect(gain_u_ff.y, addFF.u1) annotation (Line(points={{-83.4,80},{44,80},{
          44,4},{49,4}},
                      color={0,0,127}));
  annotation (defaultComponentName="PID",
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}}), graphics={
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
        Line(points={{-80,-80},{-80,-20},{30,60},{80,60}}, color={0,0,127}),
        Text(
          extent={{-20,-20},{80,-60}},
          textColor={192,192,192},
          textString="%controllerType"),
        Line(
          visible=strict,
          points={{30,60},{81,60}},
          color={255,0,0})}),
    Documentation(info="<html>
<p>P, PI, PD or PID controller with limited output, made from <a href=\"modelica://Modelica.Blocks.Continuous.LimPID\">Modelica.Blocks.Continuous.LimPID</a>. It adds an output bias, factors on the inputs, a derivative of the measurement alone and a reset. See [Astrom1995, ch. 3] for the design. The original block describes the tuning and the choices of <code>initType</code>.</p>
<h4>Equations</h4>
<pre>y = k*(P + I + D) + yb + k_ff*u_ff, limited to yMin ... yMax
P = wp*k_s*u_s - k_m*u_m</pre>
<h4>Use</h4>
<ul>
<li>Set <code>k</code>, <code>Ti</code> and <code>Td</code> for your plant, and <code>yMin</code> and <code>yMax</code> for your device: by default there are no limits.</li>
<li>With a derivative part, use <code>initType = InitialOutput</code>, or <code>InitialState</code> with <code>xd_start</code> equal to the start value of <code>k_m*u_m</code>, or of <code>wd*k_s*u_s - k_m*u_m</code> with <code>derMeas = false</code>. Otherwise the output starts with a jump, of <code>-k*Nd*k_m*u_m</code> before the limits with <code>derMeas = true</code>, which also shifts the integral part at a limit.</li>
<li><code>InitialOutput</code> needs a PI or PID controller.</li>
<li>Where a larger output lowers the measurement, as with a cooling flow, <code>k</code> must be negative.</li>
<li>With <code>derMeas = true</code> the derivative part uses <code>-k_m*u_m</code> only and <code>wd</code> has no effect. With <code>derMeas = false</code> it uses <code>wd*k_s*u_s - k_m*u_m</code>: for the derivative of the control error also set <code>wd = 1</code>.</li>
<li>With <code>initType = NoInit</code> the derivative part is 0 at the start, unless <code>xd_start</code> is given.</li>
<li>A reset changes the integrator so that <code>k*(P + I + D)</code> takes the reset value; <code>yb</code> and the feed forward are added to it. It needs a PI or PID controller: with P or PD it does nothing.</li>
</ul>
<h4>References</h4>
<p>[Astrom1995] &Aring;str&ouml;m, K. J. and H&auml;gglund, T. <i>PID Controllers: Theory, Design, and Tuning</i>. Instrument Society of America, 2nd edition, 1995.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Controls/LimPID.html\">PID controller</a> (web page).</p>
</html>"),
    Diagram(graphics={         Text(
          extent={{-98,106},{-158,96}},
          textColor={0,0,255},
          textString="(feed-forward)")}));
end LimPID;
