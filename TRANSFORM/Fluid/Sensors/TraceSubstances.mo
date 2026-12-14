within TRANSFORM.Fluid.Sensors;
model TraceSubstances "Ideal one port trace substances sensor"
  extends BaseClasses.PartialAbsoluteSensor;
  extends BaseClasses.PartialMultiSensor_1values(final var=C,
      redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.PrefixMultipliers.to_none
      constrainedby SItf.Conversions.Functions.PrefixMultipliers.BaseClasses.to);
  parameter String substanceName = "CO2" "Name of the substance, as in Medium.extraPropertiesNames";
  Modelica.Blocks.Interfaces.RealOutput C "Trace substance in port medium"
    annotation (Placement(transformation(extent={{100,-10},{120,10}}),
        iconTransformation(extent={{50,-10},{70,10}})));
protected
  parameter Integer ind(fixed=false)
    "Index of species in vector of auxiliary substances";
  Medium.ExtraProperty CVec[Medium.nC](
      quantity=Medium.extraPropertiesNames)
    "Trace substances vector, needed because indexed argument for the operator inStream is not supported";
initial algorithm
  ind:= -1;
  for i in 1:Medium.nC loop
    if ( Modelica.Utilities.Strings.isEqual(Medium.extraPropertiesNames[i], substanceName)) then
      ind := i;
    end if;
  end for;
  assert(ind > 0, "Trace substance '" + substanceName + "' is not present in medium '"
         + Medium.mediumName + "'.\n"
         + "Check sensor parameter and medium model.");
equation
  CVec = inStream(port.C_outflow);
  C = CVec[ind];
annotation (defaultComponentName="traceSubstance",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}), graphics={
        Text(
          extent={{-20,14},{-120,-16}},
          textColor={0,0,0},
          textString="C"),
        Line(points={{0,-26},{0,-100}}, color={0,127,255})}),
  Documentation(info="<html>
<p>One trace substance in the fluid that arrives at a connection. The amount is per mass of fluid, not per volume. It is a one port sensor; <a href=\"modelica://TRANSFORM.Fluid.Sensors\">Sensors</a> compares the kinds.</p>
</html>"));
end TraceSubstances;
