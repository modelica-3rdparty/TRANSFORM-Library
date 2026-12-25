within TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.SinglePhase.InternalFlow;
function Nu_Turbulent_Local_Developed
  "Turbulent | Local | Pipe"
  input SI.ReynoldsNumber Re "Reynolds number";
  input SI.PrandtlNumber Pr "Prandtl number";
  input SI.Length x "Distance from the start of heat transfer";
  input SI.Length dimension
    "Characteristic dimension (e.g., hydraulic diameter)";
  input SI.Height roughness=2.5e-5 "Average height of surface asperities";
  output SI.NusseltNumber Nu "Nusselt number";
protected
  Real Xi_smooth "Friction factor - S1:Eq. G1-27";
  SI.NusseltNumber Nu_smooth "Smooth pipe Nusselt number  - S1:Eq. G1-28";
  Real Xi_rough "Friction factor - S2:Eq. 5-65";
  SI.NusseltNumber Nu_rough "Rough pipe Nusselt number  - S2:Eq. 5-84";
  SI.ReynoldsNumber Re_int = max(2300,Re) "Internal Re to avoid illegal mathematical operations";
algorithm
  Xi_smooth := (1.8*Modelica.Math.log10(Re_int) - 1.5)^(-2);
  Nu_smooth := 0.125*Xi_smooth*Re_int*Pr/(1 + 12.7*(0.125*Xi_smooth)^0.5*(Pr^(2/3)
     - 1));
  Xi_rough := (-2.0*Modelica.Math.log10(2*roughness/(7.54*dimension) - 5.02/Re_int*
    Modelica.Math.log10(2*roughness/(7.54*dimension) + 13/Re_int)))^(-2);
  Nu_rough := 0.125*Xi_rough*(Re_int - 1000)*Pr/(1 + 12.7*(0.125*Xi_rough)^0.5*(Pr^
    (2/3) - 1))*(1 + (dimension/x)^(2/3)/3);
  Nu := TRANSFORM.Math.spliceTanh(
    Nu_rough,
    Nu_smooth,
    roughness - 0.0001,
    0.00001);
  annotation (Documentation(info="<html>
<p>Local Nusselt number of turbulent flow in a pipe, with one equation for smooth pipes [VDI2010] and one for rough pipes [Nellis2009].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers of 2300 to 1000000 and Prandtl numbers of 0.1 to 1000, so not for liquid metals.</li>
<li>A <code>roughness</code> of 0.1 mm divides the two, with a smooth change from 0.09 to 0.11 mm. Below 0.09 mm, also with the default, neither <code>roughness</code> nor <code>x</code> changes the result: the equation for smooth pipes has no factor for the entrance length, where the heat transfer is higher. The one for rough pipes has the factor <code>1 + (dimension/x)^(2/3)/3</code>.</li>
<li>Below a Reynolds number of 2300 the result stays at the value for 2300, also at zero flow. Join it with a laminar Nusselt number, as <code>Nu_Overall_Local_Developed_Circular</code> does.</li>
</ul>
<h4>References</h4>
<p>[VDI2010] <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[Nellis2009] Nellis, G. and Klein, S. <i>Heat Transfer</i>. 2009.</p>
</html>"));
end Nu_Turbulent_Local_Developed;
