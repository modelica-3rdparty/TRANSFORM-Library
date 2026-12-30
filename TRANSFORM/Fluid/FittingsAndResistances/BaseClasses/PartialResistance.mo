within TRANSFORM.Fluid.FittingsAndResistances.BaseClasses;
partial model PartialResistance "Base class for flow resistances with the state of the arriving fluid"
  extends PartialResistanceInterface;

  Medium.ThermodynamicState state "Fluid state used for the properties";
  SI.PressureDifference dp "Pressure drop, port_a.p - port_b.p";
  SI.MassFlowRate m_flow "Mass flow rate from port_a to port_b";

  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));

  parameter Boolean showDP=true "= true to show the pressure drop on the icon" annotation (Dialog(tab="Visualization"));
  parameter Integer precision(min=0) = 3 "# of decimals displayed" annotation (Dialog(tab="Visualization"));
  replaceable function iconUnit =
      SItf.Conversions.Functions.Pressure_Pa.to_MPa
      constrainedby SItf.Conversions.Functions.Pressure_Pa.BaseClasses.to
    "Unit for icon display" annotation (choicesAllMatching=true,Dialog(tab="Visualization"));
  Real dp_display = iconUnit(dp) "Pressure drop in the unit shown on the icon";
protected
  // A class that calculates the flow from dp modifies these two, so that no equation system arises
  Real x_flow=m_flow "Quantity with the sign of the flow, chooses between the fluid at port_a and at port_b";
  parameter Real x_flow_smooth=1e-6 "Value of x_flow below which the fluids at the two ports are blended";
equation

  port_a.m_flow + port_b.m_flow = 0;
  dp = port_a.p - port_b.p;

  m_flow = port_a.m_flow;

  state = Medium.setState_phX(
    Modelica.Fluid.Utilities.regStep(x_flow, port_a.p, port_b.p, x_flow_smooth),
    Modelica.Fluid.Utilities.regStep(x_flow, inStream(port_a.h_outflow), inStream(port_b.h_outflow), x_flow_smooth),
    // Whole vectors, not one element after the other: Dymola cannot translate inStream(port.Xi_outflow[i]) in an array constructor
    Modelica.Fluid.Utilities.regStep(x_flow, inStream(port_a.Xi_outflow), inStream(port_b.Xi_outflow), x_flow_smooth));

  // Stream variables balance
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
  port_a.Xi_outflow = inStream(port_b.Xi_outflow);
  port_b.Xi_outflow = inStream(port_a.Xi_outflow);
  port_a.C_outflow = inStream(port_b.C_outflow);
  port_b.C_outflow = inStream(port_a.C_outflow);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Bitmap(extent={{-60,-60},{60,60}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/Resistance_Fluid.jpg"),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName)),
        Text(
          extent={{-60,100},{60,60}},
          textColor={0,0,0},
          textString=DynamicSelect("0.0", String(dp_display, format="1." + String(precision) + "f")),
          visible=showDP)}), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the simple resistances: the flow at the two ports is equal, no mass or energy is stored, and the enthalpy passes unchanged. The fluid properties are those of the fluid that arrives, at <code>port_a</code> or, in reversed flow, at <code>port_b</code>.</p>
</html>"));
end PartialResistance;
