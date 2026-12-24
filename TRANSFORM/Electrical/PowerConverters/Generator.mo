within TRANSFORM.Electrical.PowerConverters;
model Generator "Synchronous generator driven by a shaft"
  parameter SI.Efficiency eta=1.0 "Power given out per power taken in, in both directions";
  parameter SI.MomentOfInertia J=0 "Moment of inertia, 0 to neglect it";
  parameter Integer nPoles=2 "# of pole pairs, half the # of poles";
  parameter SI.Frequency f_start=60 "Start frequency, which gives the start speed of the shaft"
    annotation (Dialog(tab="Initialization"));
  /* Assumptions */
  parameter Modelica.Fluid.Types.Dynamics momentumDynamics=
    Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Formulation of the momentum balance of the shaft"
    annotation(Evaluate=true, Dialog(tab = "Assumptions", group="Dynamics"));
  SI.Power Q_mech "Power from the shaft";
  SI.Power Q_elec "Electrical power delivered at the port";
  SI.Power Q_loss "Power that speeds up the inertia J";
  SI.Torque tau "Torque at the shaft";
  SI.AngularVelocity omega_m(start=2*Modelica.Constants.pi*
        f_start/nPoles) "Angular velocity of the shaft";
  SI.AngularVelocity omega_e "Angular frequency of the electrical side";
  Modelica.Units.NonSI.AngularVelocity_rpm shaft_rpm=
      Modelica.Units.Conversions.to_rpm(omega_m) "Shaft rotational speed";
  SI.Frequency f "Electrical frequency";
  Interfaces.ElectricalPowerPort_Flow port "Electrical port" annotation (Placement(transformation(
          extent={{90,-10},{110,10}}, rotation=0), iconTransformation(extent={{90,-10},
            {110,10}})));
  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft(phi(start=0)) "Shaft that drives the generator" annotation (Placement(
        transformation(extent={{-110,-10},{-90,10}}, rotation=0),
        iconTransformation(extent={{-110,-10},{-90,10}})));
initial equation
  if momentumDynamics == Modelica.Fluid.Types.Dynamics.SteadyStateInitial then
    der(omega_m) = 0;
  end if;
equation
  omega_m =der(shaft.phi)   "Mechanical boundary condition";
  omega_e = omega_m*nPoles;
  f = omega_e/(2*Modelica.Constants.pi) "Electrical frequency";
  Q_mech = omega_m*tau;
  if J > 0 then
    Q_loss = J*der(omega_m)*omega_m;
  else
    Q_loss = 0;
  end if;
  // Energy balance: the power taken is larger than the power given by the factor 1/eta
  Q_elec = smooth(0, noEvent(if Q_mech - Q_loss >= 0 then eta*(Q_mech - Q_loss) else (Q_mech - Q_loss)/eta));
  // Boundary Conditions
  f =port.f;
  Q_elec =-port.W;
  tau =shaft.tau;
  annotation (defaultComponentName="generator",
    Icon(graphics={                          Line(points={{60,0},{90,0}},
          color={255,0,0},
          thickness=0.5),
        Rectangle(
          extent={{-102,6},{-60,-6}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={160,160,164}),    Ellipse(
              extent={{60,-60},{-60,60}},
              lineColor={0,0,0},
              lineThickness=0.5,
              fillColor={255,255,255},
              fillPattern=FillPattern.Solid),
                         Text(
              extent={{-26,24},{28,-28}},
              textColor={0,0,0},
              textString="G"),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={238,46,47},
          textString="%name")}),
    Documentation(info="<html>
<p>Synchronous generator between a shaft and an electrical port, whose frequency is proportional to the shaft speed. Connected to a component that sets the frequency, such as <a href=\"modelica://TRANSFORM.Electrical.Grid\">Grid</a>, it holds the shaft at the matching speed. <a href=\"modelica://TRANSFORM.Electrical.PowerConverters.Generator_Basic\">Generator_Basic</a> holds a fixed speed and has no electrical port.</p>
<p>The frequency is <code>nPoles*omega_m/(2*pi)</code>, with <code>nPoles</code> the number of pole pairs: at 60 Hz a machine with 2 poles (<code>nPoles = 1</code>) turns at 3600 rpm, one with 4 poles (<code>nPoles = 2</code>) at 1800 rpm.</p>
<p>If the grid drives the shaft, both powers are negative and the grid gives more than the shaft takes: <code>Q_elec = Q_mech/eta</code>.</p>
</html>"));
end Generator;
