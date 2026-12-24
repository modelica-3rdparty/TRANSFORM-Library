within TRANSFORM.Controls;
model LimPID_HysteresisTimer
  "LimPID with hysteresis and a minimum time off"
  import InitPID =
         Modelica.Blocks.Types.Init;
  import Modelica.Blocks.Types.Init;
  import Modelica.Blocks.Types.SimpleController;
  extends Modelica.Blocks.Interfaces.SVcontrol;
  parameter SimpleController controllerType=
         SimpleController.PID "Type of controller";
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
  parameter Real yMax(start=1)=Modelica.Constants.inf "Upper limit of output";
  parameter Real yMin=-yMax "Lower limit of output while on";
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
    "Start or guess value of the state of the derivative part"
    annotation (Dialog(tab="Initialization",
                         enable=controllerType==SimpleController.PD or
                                controllerType==SimpleController.PID));
  parameter Real y_start=0 "Start value of the output with initType = InitialOutput"
    annotation(Dialog(enable=initType == .Modelica.Blocks.Types.Init.InitialOutput,    tab=
          "Initialization"));
  parameter Boolean strict=false "= true, if strict limits with noEvent(..)"
    annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="Advanced"));
  parameter Real minOffTime=600
    "Minimum time off before the controller can turn on"
      annotation (Dialog(group="Hysteresis"));
  parameter Boolean directActing=true
    "= true for y to rise with u_s - u_m, false for y to fall: on while the measurement is above the set point, as for a cooler"
    annotation (Dialog(group="Hysteresis"));
  parameter Real eOn = 1
    "Control error u_s - u_m above which the controller turns on; u_m - u_s with directActing = false"
    annotation (Dialog(group="Hysteresis"));
  parameter Real eOff = -eOn "Control error u_s - u_m below which the controller turns off; u_m - u_s with directActing = false"
    annotation (Dialog(group="Hysteresis"));
  parameter Boolean pre_y_start=false
    "Start value of the hysteresis, true for on"
    annotation (Dialog(group="Hysteresis"));
  Modelica.Blocks.Interfaces.RealOutput tOn "Time since the controller turned on, 0 while off"
    annotation (Placement(transformation(extent={{100,70},{120,90}})));
  Modelica.Blocks.Interfaces.RealOutput tOff "Time since the controller turned off, 0 while on"
    annotation (Placement(transformation(extent={{100,30},{120,50}})));
  LimPID PID(
    final controllerType=controllerType,
    final k=if directActing then k else -k,
    final Ti=Ti,
    final Td=Td,
    final wp=wp,
    final wd=wd,
    final Ni=Ni,
    final Nd=Nd,
    final initType=initType,
    final xi_start=xi_start,
    final xd_start=xd_start,
    final y_start=y_start,
    final yMin=yMin,
    final yMax=yMax,
    final strict=strict,
    derMeas=derMeas,
    yb=yb,
    k_s=k_s,
    k_m=k_m)             "Controller used while on"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}})));
  TRANSFORM.Blocks.OffTimer offHys "Time since the control error fell below eOff"
    annotation (Placement(transformation(extent={{-20,0},{0,20}})));
  Modelica.Blocks.Logical.Timer onTimer "Time on"
    annotation (Placement(transformation(extent={{-20,70},{0,90}})));
  Modelica.Blocks.Logical.Timer offTimer "Time off"
    annotation (Placement(transformation(extent={{20,30},{40,50}})));
         Modelica.Blocks.Interfaces.BooleanOutput on
    "= true while the controller is on"        annotation (Placement(
        transformation(extent={{100,-90},{120,-70}})));
  Modelica.Blocks.Math.Feedback feeBac "Control error u_s - u_m"
    annotation (Placement(transformation(extent={{-90,-10},{-70,10}})));
  Modelica.Blocks.Logical.Hysteresis hys(
    final pre_y_start=pre_y_start,
    final uLow=eOff,
    final uHigh=eOn) "Switches the controller on and off"
    annotation (Placement(transformation(extent={{-60,-10},{-40,10}})));
protected
  Modelica.Blocks.Math.Gain sigErr(final k=if directActing then +1 else -1)
    "Control error with the sign of its direction"
    annotation (Placement(transformation(extent={{-69,-3},{-63,3}})));
  Modelica.Blocks.Sources.Constant zer(final k=0) "Zero signal"
    annotation (Placement(transformation(extent={{20,-80},{40,-60}})));
  Modelica.Blocks.Logical.Switch switch2
    annotation (Placement(transformation(extent={{62,-50},{82,-30}})));
  Modelica.Blocks.Logical.GreaterEqualThreshold greaterEqualThreshold(threshold=
       minOffTime)
    annotation (Placement(transformation(extent={{20,0},{40,20}})));
  Modelica.Blocks.Logical.And and3
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Modelica.Blocks.Logical.Not not1
    annotation (Placement(transformation(extent={{-20,30},{0,50}})));
  Modelica.Blocks.Logical.Switch switch1
    annotation (Placement(transformation(extent={{-40,-60},{-20,-40}})));
equation
  connect(u_m,PID. u_m) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,-105.5},{-6.66131e-16,-105.5},{
          -6.66131e-16,-91},{4.44089e-16,-91},{4.44089e-16,-62}},
      color={0,0,127}));
  connect(zer.y,switch2. u3) annotation (Line(
      points={{41,-70},{50,-70},{50,-48},{60,-48}},
      color={0,0,127}));
  connect(switch2.y, y) annotation (Line(
      points={{83,-40},{96,-40},{96,5.55112e-16},{110,5.55112e-16}},
      color={0,0,127}));
  connect(and3.y,switch2. u2) annotation (Line(
      points={{81,6.10623e-16},{90,6.10623e-16},{90,-20},{52,-20},{52,-40},{60,
          -40}},
      color={255,0,255}));
  connect(greaterEqualThreshold.y, and3.u1) annotation (Line(
      points={{41,10},{50,10},{50,6.66134e-16},{58,6.66134e-16}},
      color={255,0,255}));
  connect(offHys.y, greaterEqualThreshold.u)   annotation (Line(
      points={{1,10},{18,10}},
      color={0,0,127}));
  connect(PID.y,switch2. u1) annotation (Line(
      points={{11,-50},{46,-50},{46,-32},{60,-32}},
      color={0,0,127}));
  connect(onTimer.y, tOn) annotation (Line(
      points={{1,80},{110,80}},
      color={0,0,127}));
  connect(offTimer.y, tOff) annotation (Line(
      points={{41,40},{110,40}},
      color={0,0,127}));
  connect(and3.y, on) annotation (Line(
      points={{81,6.10623e-16},{90,6.10623e-16},{90,-80},{110,-80}},
      color={255,0,255}));
  connect(and3.y, onTimer.u) annotation (Line(
      points={{81,6.10623e-16},{90,6.10623e-16},{90,60},{-40,60},{-40,80},{-22,
          80}},
      color={255,0,255}));
  connect(and3.y, not1.u) annotation (Line(
      points={{81,6.10623e-16},{90,6.10623e-16},{90,60},{-40,60},{-40,40},{-22,
          40}},
      color={255,0,255}));
  connect(not1.y, offTimer.u) annotation (Line(
      points={{1,40},{18,40}},
      color={255,0,255}));
  connect(and3.y, switch1.u2) annotation (Line(
      points={{81,6.10623e-16},{90,6.10623e-16},{90,-20},{-60,-20},{-60,-50},{
          -42,-50}},
      color={255,0,255}));
  connect(u_s, switch1.u1) annotation (Line(
      points={{-120,1.11022e-15},{-92,1.11022e-15},{-92,-42},{-42,-42}},
      color={0,0,127}));
  connect(u_m, switch1.u3) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,-90},{-80,-90},{-80,-58},{-42,
          -58}},
      color={0,0,127}));
  connect(switch1.y,PID. u_s) annotation (Line(
      points={{-19,-50},{-12,-50}},
      color={0,0,127}));
  connect(u_s, feeBac.u1) annotation (Line(
      points={{-120,1.11022e-15},{-112,1.11022e-15},{-112,1.77635e-15},{-104,
          1.77635e-15},{-104,6.66134e-16},{-88,6.66134e-16}},
      color={0,0,127}));
  connect(u_m, feeBac.u2) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,-90},{-80,-90},{-80,-8}},
      color={0,0,127}));
  connect(feeBac.y, sigErr.u) annotation (Line(
      points={{-71,0},{-69.6,0}},
      color={0,0,127}));
  connect(sigErr.y, hys.u) annotation (Line(
      points={{-62.7,0},{-62,0}},
      color={0,0,127}));
  connect(hys.y, offHys.u) annotation (Line(
      points={{-39,6.10623e-16},{-30,6.10623e-16},{-30,10},{-22,10}},
      color={255,0,255}));
  connect(hys.y, and3.u2) annotation (Line(
      points={{-39,6.10623e-16},{-30,6.10623e-16},{-30,-8},{58,-8}},
      color={255,0,255}));
  annotation ( Icon(graphics={
        Polygon(
          points={{-80,94},{-88,72},{-72,72},{-80,94}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{90,-76},{68,-68},{68,-84},{90,-76}},
          lineColor={192,192,192},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Line(points={{-90,-76},{82,-76}}, color={192,192,192}),
        Line(points={{-80,84},{-80,-84}}, color={192,192,192}),
        Line(points={{-80,-76},{-48,-76},{-48,30},{2,40},{54,-42},{54,-76},{64,
              -76}}, color={0,0,127})}),
   defaultComponentName="PID",
Documentation(
info="<html>
<p><a href=\"modelica://TRANSFORM.Controls.LimPID_Hysteresis\">LimPID_Hysteresis</a> that also stays off for at least <code>minOffTime</code> after the control error fell below <code>eOff</code>, so that it cannot switch on and off in quick succession.</p>
<ul>
<li>The time also counts from the start of the simulation: the controller cannot switch on during the first <code>minOffTime</code> of a run, also with <code>pre_y_start = true</code>.</li>
</ul>
</html>", revisions="<html>
<p>Modified from IBPSA Library</p>
</html>"));
end LimPID_HysteresisTimer;
