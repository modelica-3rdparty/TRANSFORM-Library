within TRANSFORM.HeatAndMassTransfer.Resistances.Heat;
model GasLayer "Resistance of a gas layer between two surfaces, by conduction and free convection"
  extends TRANSFORM.HeatAndMassTransfer.Resistances.Heat.BaseClasses.PartialResistance;
  import TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.FreeConvection;
  replaceable package Medium = Modelica.Media.Air.MoistAir constrainedby Modelica.Media.Interfaces.PartialMedium
    "Gas in the layer" annotation (choicesAllMatching=true);
  parameter Boolean isHorizontal=false
    "= true for a horizontal layer with port_a at the lower surface, = false for a vertical layer"
    annotation (Evaluate=true);
  input SI.Length L "Thickness of the layer, from surface to surface" annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea "Area of one surface" annotation (Dialog(group="Inputs"));
  input SI.Length height=sqrt(surfaceArea) "Height of a vertical layer"
    annotation (Dialog(group="Inputs", enable=not isHorizontal));
  input SI.AbsolutePressure p=1e5 "Pressure of the gas" annotation (Dialog(group="Inputs"));
  input SI.Acceleration g_n=Modelica.Constants.g_n "Gravitational acceleration"
    annotation (Dialog(group="Inputs"));
  TRANSFORM.Media.BaseProperties1Phase medium(redeclare package Medium = Medium, state=
        Medium.setState_pTX(p, 0.5*(port_a.T + port_b.T), Medium.X_default)) "Gas at the mean temperature"
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
  SI.PrandtlNumber Pr "Prandtl number";
  SI.RayleighNumber Ra "Rayleigh number based on L";
  SI.NusseltNumber Nu "Nusselt number based on L, 1 for conduction alone";
equation
  Pr = medium.mu*medium.cp/medium.lambda;
  Ra = Pr*TRANSFORM.Utilities.CharacteristicNumbers.GrashofNumber_buoyancy(
    g_n,
    Medium.isobaricExpansionCoefficient(medium.state),
    port_a.T - port_b.T,
    L,
    medium.d,
    medium.mu);
  if isHorizontal then
    // Only a warmer lower surface sets the gas in motion
    Nu = FreeConvection.Nu_Hollands_HorizontalLayer(if port_a.T > port_b.T then Ra else 0, Pr);
  else
    Nu = FreeConvection.Nu_Wright_VerticalLayer(Ra, height/L);
  end if;
  R = L/max(Modelica.Constants.eps, Nu*medium.lambda*surfaceArea);
  annotation (defaultComponentName="gasLayer",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Heat that passes from one surface to another through a closed layer of gas, such as the gap between a vessel and its guard vessel or between two plates of a roof. The gas conducts heat, and moves by itself when the layer is thick and the temperature difference large enough. It stores no heat.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Two flat, parallel surfaces, each with one temperature, and closed edges. A gap between two cylinders counts as flat when it is thin against their diameter.</li>
<li>In a horizontal layer the gas moves only while the lower surface, at <code>port_a</code>, is the warmer one.</li>
<li>Measured with vertical layers whose height is 5 to 110 times the thickness. There is no message outside this range.</li>
<li>Radiation is not in it: connect <code>Radiation</code> to the same two ports.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatAndMassTransfer/ClosureRelations/HeatTransfer/Models/FreeConvection.html\">Free convection at surfaces and in gas layers</a> (web page).</p>
</html>"));
end GasLayer;
