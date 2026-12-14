within TRANSFORM.Blocks;
block LinearDependency
  "Linear combination of two inputs"
  extends Modelica.Blocks.Interfaces.SI2SO;
  input Real k0=1 "Factor on the sum" annotation(Dialog(group="Input"));
  input Real k1=1 "Factor on u1" annotation(Dialog(group="Input"));
  input Real k2=1 "Factor on u2" annotation(Dialog(group="Input"));
  Real k1u1=k1*u1 "Contribution of u1 before k0";
  Real k2u2=k2*u2 "Contribution of u2 before k0";
equation
  y = k0*(k1u1 + k2u2);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,
            -100},{100,100}}), graphics={
        Line(
          points={{-100,60},{100,0},{-100,-60}},
          color={0,0,127}),
        Text(
          extent={{-14,88},{94,32}},
          textString="%k1"),
        Text(
          extent={{-40,-48},{96,-96}},
          textString="%k2"),
        Text(
          extent={{-94,26},{8,-30}},
          textString="%k0")}), Documentation(info="<html>
<p>Linear combination of the two inputs: <code>y = k0*(k1*u1 + k2*u2)</code></p>
</html>"));
end LinearDependency;
