within TRANSFORM.Electrical.PowerConverters;
model Generator_Basic "Generator that holds a shaft at a fixed speed"
  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft "Shaft that drives the generator" annotation (Placement(
        transformation(extent={{-110,-10},{-90,10}}, rotation=0),
        iconTransformation(extent={{-111,-11},{-91,9}})));
  SI.Angle phi(start=0,fixed=true) "Rotation angle of the shaft";
  SI.AngularVelocity omega_m "Angular velocity of the shaft";
  SI.AngularAcceleration a
    "Angular acceleration of the shaft, 0";
  parameter Real efficiency=0.99 "Power given out per power taken in, in both directions; with 0 there is no electrical power";
  parameter SI.AngularVelocity omega_nominal=50*2*3.14
    "Fixed speed of the shaft";
  Modelica.Units.SI.Power power "Electrical power generated, negative if taken";
equation
  // Assumes that the rotational inertia rotates with a fixed speed, i.e. the acceleration is 0
  power = smooth(0, noEvent(if shaft.tau*omega_m >= 0 or efficiency <= 0 then shaft.tau*omega_m*efficiency else shaft.tau*omega_m/efficiency));
  phi =shaft.phi;
  der(phi) = omega_m;
  omega_m = omega_nominal;
  a = 0;
  annotation (defaultComponentName="generator",
    Icon(graphics={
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
              textString="G")}),
    Documentation(info="<html>
<p>Holds a shaft at the fixed speed <code>omega_nominal</code> and calculates the electrical power from the torque of the shaft. It has no electrical port; <a href=\"modelica://TRANSFORM.Electrical.PowerConverters.Generator\">Generator</a> has one.</p>
</html>"));
end Generator_Basic;
