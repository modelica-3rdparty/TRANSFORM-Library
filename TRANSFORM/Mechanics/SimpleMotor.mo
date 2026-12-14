within TRANSFORM.Mechanics;
model SimpleMotor
  "DC motor model (based on DriveLib model)"
  parameter Modelica.Units.SI.Resistance Rm=10 "Armature resistance";
  parameter Modelica.Units.SI.Inductance Lm=1 "Armature inductance";
  parameter Real kT=1 "Torque constant [N.m/A]";
  parameter Modelica.Units.SI.Inertia Jm=10 "Rotor inertia";
  parameter Real dm(
    final unit="N.m.s/rad",
    final min=0) = 0 "Damping constant";
  Modelica.Units.NonSI.AngularVelocity_rpm n "Rotor speed";
  Modelica.Electrical.Analog.Sources.SignalVoltage Vs "Armature voltage source" annotation (Placement(
        transformation(
        origin={-70,0},
        extent={{10,-10},{-10,10}},
        rotation=90)));
  Modelica.Electrical.Analog.Basic.Ground G "Electrical ground" annotation (Placement(
        transformation(extent={{-80,-60},{-60,-40}}, rotation=0)));
  Modelica.Electrical.Analog.Basic.Resistor R(R=Rm) "Armature resistance" annotation (Placement(
        transformation(extent={{-60,30},{-40,50}}, rotation=0)));
  Modelica.Electrical.Analog.Basic.Inductor L(L=Lm) "Armature inductance" annotation (Placement(
        transformation(extent={{-20,30},{0,50}}, rotation=0)));
  Modelica.Electrical.Analog.Basic.RotationalEMF emf(k=kT) "Conversion of current to torque" annotation (
      Placement(transformation(extent={{0,-10},{20,10}}, rotation=0)));
  Modelica.Blocks.Interfaces.RealInput inPort "Armature voltage [V]" annotation (Placement(
        transformation(extent={{-108,-10},{-90,10}}, rotation=0)));
  Modelica.Mechanics.Rotational.Components.Inertia J(J=Jm) "Rotor inertia" annotation (
      Placement(transformation(extent={{48,-10},{68,10}}, rotation=0)));
  Modelica.Mechanics.Rotational.Interfaces.Flange_b flange_b "Shaft to the load" annotation (
      Placement(transformation(extent={{88,-12},{112,12}}, rotation=0)));
  Modelica.Mechanics.Rotational.Components.Fixed Fixed "Motor housing" annotation (
      Placement(transformation(extent={{26,-52},{46,-32}}, rotation=0)));
  Modelica.Mechanics.Rotational.Components.Damper Damper(d=dm) "Viscous damping of the rotor" annotation (
      Placement(transformation(
        origin={36,-22},
        extent={{-10,-10},{10,10}},
        rotation=90)));
equation
  n =Modelica.Units.Conversions.to_rpm(J.w);
  connect(R.n, L.p) annotation (Line(points={{-40,40},{-20,40}}));
  connect(L.n, emf.p) annotation (Line(points={{0,40},{10,40},{10,10}}));
  connect(emf.flange, J.flange_a) annotation (Line(points={{20,0},{48,0}}));
  connect(R.p, Vs.p) annotation (Line(points={{-60,40},{-70,40},{-70,10}}));
  connect(Vs.n, emf.n)
    annotation (Line(points={{-70,-10},{-70,-20},{10,-20},{10,-10}}));
  connect(G.p, Vs.n) annotation (Line(points={{-70,-40},{-70,-10}}));
  connect(J.flange_b, flange_b) annotation (Line(points={{68,0},{100,0}}));
  connect(inPort, Vs.v)
    annotation (Line(points={{-99,0},{-82,4.28626e-16}}));
  connect(Fixed.flange, Damper.flange_a)
    annotation (Line(points={{36,-42},{36,-32}}, color={0,0,0}));
  connect(Damper.flange_b, J.flange_a)
    annotation (Line(points={{36,-12},{36,0},{48,0}}, color={0,0,0}));
  annotation (
    Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}},
        grid={2,2}), graphics={Rectangle(
              extent={{60,6},{96,-6}},
              lineColor={0,0,0},
              fillColor={95,95,95},
              fillPattern=FillPattern.HorizontalCylinder),
                                             Rectangle(
              extent={{-60,40},{60,-40}},
              lineColor={0,0,0},
              fillPattern=FillPattern.HorizontalCylinder,
              fillColor={127,127,0}),        Line(points={{-90,0},{-60,0}}),
          Text(extent={{-80,100},{80,60}}, textString="%name"),Polygon(
              points={{-60,-80},{-30,-40},{30,-40},{60,-80},{60,-80},{-60,-80}},
              lineColor={0,0,0},
              pattern=LinePattern.None,
              fillPattern=FillPattern.VerticalCylinder,
              fillColor={0,0,0})}),
    Documentation(info="<html>
<p>DC motor with the resistance and inductance of its armature, the inertia of its rotor and viscous damping. <code>inPort</code> is the armature voltage, not a speed: the speed settles where the torque of the motor and the load balance. For a shaft at a set speed, use <a href=\"modelica://TRANSFORM.Mechanics.Rotational.Sources.VariableSpeed\">VariableSpeed</a>.</p>
</html>"),
    Diagram(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}},
        grid={2,2})));
end SimpleMotor;
