within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
function dp_DP "Pressure drop as a function of mass flow rate"
  import Modelica.Constants.pi;
  import Modelica.Math;
  extends Modelica.Icons.Function;
  //input records
  input dp_IN_con IN_con "Geometry and constants of the friction relation"
    annotation (Dialog(group="Constant inputs"));
  input dp_IN_var IN_var "Fluid properties at both ports"
    annotation (Dialog(group="Variable inputs"));
  input SI.MassFlowRate m_flow "Mass flow rate"
    annotation (Dialog(group="Input"));
  input SI.MassFlowRate m_flow_small=0.01
    "Not used; friction is smooth through zero flow";
  //Outputs
  output SI.Pressure DP "Pressure drop (port_a.p - port_b.p)";
protected
  Real diameter = 0.5*(IN_con.diameter_a+IN_con.diameter_b) "Average diameter";
  Real crossArea = 0.5*(IN_con.crossArea_a+IN_con.crossArea_b)
    "Average cross area";
  SI.DynamicViscosity mu "Upstream viscosity";
  SI.Density rho "Upstream density";
  SI.ReynoldsNumber Re "Reynolds number";
  Real fLDplusK_Re2 "Modified loss coefficient";
algorithm
  // Determine upstream density and upstream viscosity
  rho     :=if m_flow >= 0 then IN_var.rho_a else IN_var.rho_b;
  mu      :=if m_flow >= 0 then IN_var.mu_a else IN_var.mu_b;
  // Determine Re, lambda2 and pressure drop
  Re := diameter*abs(m_flow)/(crossArea*mu);
  fLDplusK_Re2 :=IN_con.A*Re^2 + IN_con.B*Re^(2 - IN_con.C);
  DP :=mu*mu/(2*rho*diameter*diameter)*
       (if m_flow >= 0 then fLDplusK_Re2 else -fLDplusK_Re2);
          annotation (smoothOrder=1, Documentation(info="<html>
<p>Pressure loss from the mass flow rate for a loss coefficient given as a function of the Reynolds number, without static head. The meaning and the range of <code>A</code>, <code>B</code> and <code>C</code> are on the page of <code>LaminarTurbulent_ReynoldsRelation</code>. <code>dp_MFLOW</code> is the exact inverse.</p>
<h4>Equations</h4>
<pre>DP = (A + B*Re^(-C))*m_flow*abs(m_flow)/(2*rho*crossArea^2),  Re = abs(m_flow)*D/(crossArea*mu)</pre>
<p><code>rho</code> and <code>mu</code> are those at the port the fluid comes from, <code>D</code> and <code>crossArea</code> the means of the two ports.</p>
</html>"));
end dp_DP;
