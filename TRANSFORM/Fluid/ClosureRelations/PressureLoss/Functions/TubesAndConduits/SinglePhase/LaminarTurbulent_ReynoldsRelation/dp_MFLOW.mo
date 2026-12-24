within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
function dp_MFLOW "Mass flow rate as a function of pressure drop"
  import Modelica.Constants.pi;
  import Modelica.Math;
  extends Modelica.Icons.Function;
  //input records
  input dp_IN_con IN_con "Geometry and constants of the friction relation"
    annotation (Dialog(group="Constant inputs"));
  input dp_IN_var IN_var "Fluid properties at both ports"
    annotation (Dialog(group="Variable inputs"));
  input SI.Pressure dp "Pressure loss" annotation (Dialog(group="Input"));
  input SI.AbsolutePressure dp_small=1
    "Not used; friction is smooth through zero flow";
  //Outputs
  output SI.MassFlowRate M_FLOW "Mass flow rate from port_a to port_b";
protected
  Real diameter=0.5*(IN_con.diameter_a + IN_con.diameter_b) "Average diameter";
  Real crossArea=0.5*(IN_con.crossArea_a + IN_con.crossArea_b)
    "Average cross area";
  SI.DynamicViscosity mu "Upstream viscosity";
  SI.Density rho "Upstream density";
  SI.ReynoldsNumber Re "Reynolds number";
  Real fLDplusK_Re2 "Modified loss coefficient";
algorithm
  // Determine upstream density, upstream viscosity, and modified loss coefficient
  rho := if dp >= 0 then IN_var.rho_a else IN_var.rho_b;
  mu := if dp >= 0 then IN_var.mu_a else IN_var.mu_b;
  fLDplusK_Re2 := abs(dp)*2*diameter*diameter*rho/(mu*mu);
  // Determine Re: solve fLDplusK_Re2 = A*Re^2 + B*Re^(2-C)
  Re := Internal.Re_of_fLDplusK_Re2(fLDplusK_Re2, IN_con.A, IN_con.B, IN_con.C);
  // Determine mass flow rate
  M_FLOW := crossArea/diameter*mu*(if dp >= 0 then Re else -Re);
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Mass flow rate from the pressure loss for a loss coefficient given as a function of the Reynolds number, without static head: the exact inverse of <code>dp_DP</code>. The meaning and the range of <code>A</code>, <code>B</code> and <code>C</code> are on the page of <code>LaminarTurbulent_ReynoldsRelation</code>. The density and the viscosity are those at the port the fluid comes from.</p>
</html>"));
end dp_MFLOW;
