within TRANSFORM.Fluid.FittingsAndResistances.BaseClasses;
partial model PartialResistanceInterface
  "Interface of the two-port resistances, for replaceable ones"
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true);
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium) "Fluid port a (design inlet)"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}}),
        iconTransformation(extent={{-80,-10},{-60,10}})));
  Interfaces.FluidPort_Flow port_b(redeclare package Medium = Medium) "Fluid port b (design outlet)"
    annotation (Placement(transformation(extent={{60,-10},{80,10}}),
        iconTransformation(extent={{60,-10},{80,10}})));
  Medium.ThermodynamicState state "Fluid state used for the properties";

  annotation (Documentation(info="<html>
<p>Interface that a replaceable resistance is constrained by: the medium, the two fluid ports and the fluid state. Resistances built on <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistance\">PartialResistance</a> and on <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew\">PartialResistancenew</a> both fit, because both base classes extend it.</p>
</html>"));
end PartialResistanceInterface;
