within TRANSFORM.Fluid.Sensors;
model TraceSubstancesTwoPort_multi
  "Ideal two port sensor for all trace substances"
  parameter Integer iDisplay = 1 "Index of the trace substance shown on the icon";
  extends BaseClasses.PartialTwoPortSensor;
  extends BaseClasses.PartialMultiSensor_1values(final var=if Medium.nC < 1 then 0 else C[iDisplay],
      redeclare replaceable function iconUnit =
        SItf.Conversions.Functions.PrefixMultipliers.to_none
      constrainedby SItf.Conversions.Functions.PrefixMultipliers.BaseClasses.to);
  Modelica.Blocks.Interfaces.RealOutput[Medium.nC] C
    "Trace substances of the passing fluid"
    annotation (Placement(transformation(
        origin={0,110},
        extent={{10,-10},{-10,10}},
        rotation=270), iconTransformation(
        extent={{10,-10},{-10,10}},
        rotation=270,
        origin={0,36})));
equation
  if allowFlowReversal then
    for i in 1:Medium.nC loop
     C[i] = Modelica.Fluid.Utilities.regStep(port_a.m_flow, port_b.C_outflow[i], port_a.C_outflow[i], m_flow_small);
    end for;
  else
    for i in 1:Medium.nC loop
     C[i] = port_b.C_outflow[i];
    end for;
  end if;
  annotation (
    defaultComponentName="sensor_C",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}}), graphics={
        Text(
          extent={{84,54},{-12,25}},
          textColor={0,0,0},
          textString="Cs"),
        Line(points={{-100,0},{-50,0}}, color={0,128,255}),
        Line(points={{50,0},{100,0}}, color={0,128,255})}),
    Documentation(info="<html>
<p>All trace substances in the fluid that passes, in the order of <code>Medium.extraPropertiesNames</code>. The amount is per mass of fluid, not per volume. It is a two port sensor; <a href=\"modelica://TRANSFORM.Fluid.Sensors\">Sensors</a> compares the kinds.</p>
</html>"));
end TraceSubstancesTwoPort_multi;
