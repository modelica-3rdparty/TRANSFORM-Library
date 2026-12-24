within TRANSFORM.Controls;
model LimPID_Hysteresis
  "LimPID that switches on and off with hysteresis"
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
  LimPID PID(
    final controllerType=controllerType,
    final k=if directActing then k else -k,
    final Ti=Ti,
    final yMax=yMax,
    final yMin=yMin,
    final wp=wp,
    final wd=wd,
    final Ni=Ni,
    final Nd=Nd,
    final initType=initType,
    final xi_start=xi_start,
    final xd_start=xd_start,
    final y_start=y_start,
    final Td=Td,
    final strict=strict,
    derMeas=derMeas,
    yb=yb,
    k_s=k_s,
    k_m=k_m) "Controller used while on"
    annotation (Placement(transformation(extent={{-30,-2},{-10,18}})));
  Modelica.Blocks.Logical.Hysteresis hys(
    final pre_y_start=pre_y_start,
    final uLow=eOff,
    final uHigh=eOn) "Switches the controller on and off"
    annotation (Placement(transformation(extent={{-30,50},{-10,70}})));
  Modelica.Blocks.Math.Feedback feeBac "Control error u_s - u_m"
    annotation (Placement(transformation(extent={{-70,50},{-50,70}})));
protected
  Modelica.Blocks.Math.Gain sigErr(final k=if directActing then +1 else -1)
    "Control error with the sign of its direction"
    annotation (Placement(transformation(extent={{-46,54},{-34,66}})));
  Modelica.Blocks.Logical.Switch swi "Output of the controller or zero"
    annotation (Placement(transformation(extent={{60,-10},{80,10}})));
  Modelica.Blocks.Sources.Constant zer(final k=0) "Zero signal"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));
  Modelica.Blocks.Logical.Switch swi1 "Set point, or the measurement while off"
    annotation (Placement(transformation(extent={{40,50},{60,70}})));
equation
  assert(eOff < eOn, "Wrong controller parameters. Require eOff < eOn.");
  connect(zer.y, swi.u3) annotation (Line(
      points={{41,-30},{48,-30},{48,-8},{58,-8}},
      color={0,0,127}));
  connect(swi.y, y) annotation (Line(
      points={{81,6.10623e-16},{88.25,6.10623e-16},{88.25,1.16573e-15},{95.5,
          1.16573e-15},{95.5,5.55112e-16},{110,5.55112e-16}},
      color={0,0,127}));
  connect(u_m, PID.u_m) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,-80},{-20,-80},{-20,-4}},
      color={0,0,127}));
  connect(hys.y, swi.u2) annotation (Line(
      points={{-9,60},{20,60},{20,6.66134e-16},{58,6.66134e-16}},
      color={255,0,255}));
  connect(PID.y, swi.u1) annotation (Line(
      points={{-9,8},{24.5,8},{58,8}},
      color={0,0,127}));
  connect(u_s, feeBac.u1) annotation (Line(
      points={{-120,1.11022e-15},{-80,1.11022e-15},{-80,60},{-68,60}},
      color={0,0,127}));
  connect(u_m, feeBac.u2) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,-80},{-60,-80},{-60,52}},
      color={0,0,127}));
  connect(feeBac.y, sigErr.u) annotation (Line(
      points={{-51,60},{-47.2,60}},
      color={0,0,127}));
  connect(sigErr.y, hys.u) annotation (Line(
      points={{-33.4,60},{-32,60}},
      color={0,0,127}));
  connect(u_s, swi1.u1) annotation (Line(
      points={{-120,1.11022e-15},{-80,1.11022e-15},{-80,80},{20,80},{20,68},{38,
          68}},
      color={0,0,127}));
  connect(hys.y, swi1.u2) annotation (Line(
      points={{-9,60},{38,60}},
      color={255,0,255}));
  connect(u_m, swi1.u3) annotation (Line(
      points={{-1.11022e-15,-120},{-1.11022e-15,52},{38,52}},
      color={0,0,127}));
  connect(swi1.y, PID.u_s) annotation (Line(
      points={{61,60},{70,60},{70,30},{-50,30},{-50,8},{-32,8}},
      color={0,0,127}));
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
        Text(
          extent={{-20,-16},{80,-56}},
          textColor={192,192,192},
          textString="PID"),
        Line(points={{-80,84},{-80,-84}}, color={192,192,192}),
        Line(points={{-80,-76},{-36,-76},{-36,-30},{36,12},{64,12}}, color={0,0,
              127}),
        Line(points={{-12,73},{-22,68},{-12,63}}),
        Line(points={{-42,68},{28,68}}),
        Line(points={{-22,39},{-12,34},{-22,29}}),
        Line(points={{-42,68},{-42,34}}),
        Line(points={{12,68},{12,34}}),
        Line(points={{-60,34},{12,34}})}),
defaultComponentName="PID",
Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Controls.LimPID\">LimPID</a> that switches itself on and off: on when <code>u_s - u_m</code> rises above <code>eOn</code>, off when it falls below <code>eOff</code>. While it is off the output is zero, also when <code>yMin</code> is larger, as for a device that runs between 0.3 and 1 or not at all.</p>
<h4>Use</h4>
<ul>
<li>For a device that lowers the measurement, such as a cooler, set <code>directActing = false</code> and keep <code>k</code> and the limits positive. The controller then is on while the measurement is above the set point: <code>eOn</code> and <code>eOff</code> are values of <code>u_m - u_s</code>.</li>
<li>The switching does not depend on the sign of <code>k</code>. With a negative <code>k</code> and <code>directActing = true</code> the controller is still on only below the set point, with a negative output, as for a heater whose heat counts as negative. With <code>yMin = 0</code> such a controller gives nothing.</li>
<li>Switching off does not reset the integrator, so the output at the next start depends on the integral left from before.</li>
</ul>
</html>", revisions="<html>
<p>Modified from IBPSA Library</p>
</html>"));
end LimPID_Hysteresis;
