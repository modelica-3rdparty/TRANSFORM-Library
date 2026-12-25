within TRANSFORM.Fluid.Volumes.BaseClasses;
record Summary_Deaerator "Summary variables of a deaerator"
  extends TRANSFORM.Icons.Record;
  Modelica.Units.SI.Temperature T_gas "Gas temperature"
    annotation (Dialog);
  Modelica.Units.SI.Temperature T_liquid "Liquid temperature"
    annotation (Dialog);
  Modelica.Units.SI.Temperature T_wall "Wall temperature"
    annotation (Dialog);
  Modelica.Units.SI.Pressure p "Pressure" annotation (Dialog);
  Modelica.Units.SI.SpecificEnthalpy h_in "Inlet specific enthalpy"
    annotation (Dialog);
  Modelica.Units.SI.SpecificEnthalpy h_out_steam
    "Outlet specific enthalpy of outgoing steam" annotation (Dialog);
  Modelica.Units.SI.SpecificEnthalpy h_out_condensate
    "Outlet specific enthalpy of outgoing condensate"
    annotation (Dialog);
  Modelica.Units.SI.Power Q_loss "Total heat flow rate to ambient"
    annotation (Dialog);
  Modelica.Units.SI.MassFlowRate m_flow_in "Mass flow rate inlet"
    annotation (Dialog);
  Modelica.Units.SI.MassFlowRate m_flow_out_steam
    "Mass flow rate of outgoing steam" annotation (Dialog);
  Modelica.Units.SI.MassFlowRate m_flow_out_condensate
    "Mass flow rate of outgoing condensate" annotation (Dialog);
  Modelica.Units.SI.Length level
    "Measured liquid level"
    annotation (Dialog);
  Modelica.Units.SI.Length level_max
    "Highest measured level"
    annotation (Dialog);
  Modelica.Units.SI.Length level_min
    "Lowest measured level"
    annotation (Dialog);
  Modelica.Units.SI.Mass m "Total fluid mass" annotation (Dialog);
  Real x "Mass fraction of vapor in the fluid volume"
    annotation (Dialog);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Quantities of a deaerator collected for plots and checks: temperatures, pressure, enthalpies, mass flow rates, levels, fluid mass and heat loss. The model fills it as <code>summary</code>; it adds nothing to the equations.</p>
</html>"));
end Summary_Deaerator;
