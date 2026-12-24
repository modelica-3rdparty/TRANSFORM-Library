within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.Internal;
function m_flow_of_dp_fric
  "Calculate mass flow rate as a function of pressure drop"
  extends Modelica.Icons.Function;
  //input records
  input dp_IN_con IN_con "Geometry and constants of the friction relation"
    annotation (Dialog(group="Constant inputs"));
  input dp_IN_var IN_var "Fluid properties at both ports"
    annotation (Dialog(group="Variable inputs"));
  input SI.Pressure dp_fric
    "Pressure loss due to friction (dp = port_a.p - port_b.p)";
  //Outputs
  output SI.MassFlowRate m_flow;
  output Real dm_flow_ddp_fric "Derivative of mass flow rate with dp_fric";
protected
  Real diameter = 0.5*(IN_con.diameter_a+IN_con.diameter_b) "Average diameter";
  Real crossArea = 0.5*(IN_con.crossArea_a+IN_con.crossArea_b)
    "Average cross area";
  SI.DynamicViscosity mu "Upstream viscosity";
  SI.Density rho "Upstream density";
  Real fLDplusK_Re2 "Modified loss coefficient";
  SI.ReynoldsNumber Re "Reynolds number";
  Real dRe_ddp "dRe/ddp";
  Real aux1;
algorithm
  // Determine upstream density and upstream viscosity
  if dp_fric >= 0 then
    rho := IN_var.rho_a;
    mu  := IN_var.mu_a;
  else
    rho := IN_var.rho_b;
    mu  := IN_var.mu_b;
  end if;
  // Positive mass flow rate
  aux1 := (2*diameter^2*rho)/(mu^2);
  fLDplusK_Re2 := abs(dp_fric)*aux1;
  // Determine Re and dRe/ddp: solve fLDplusK_Re2 = A*Re^2 + B*Re^(2-C)
  Re := Re_of_fLDplusK_Re2(fLDplusK_Re2, IN_con.A, IN_con.B, IN_con.C);
  dRe_ddp := Re_of_fLDplusK_Re2_der(fLDplusK_Re2, IN_con.A, IN_con.B, IN_con.C, aux1);
  // Determine mass flow rate
  m_flow := crossArea/diameter*mu*(if dp_fric >= 0 then Re else -Re);
  // Determine derivative of mass flow rate with dp_fric
  dm_flow_ddp_fric := crossArea/diameter*mu*dRe_ddp;
  annotation (smoothOrder=1, Documentation(info="<html>
<p>Mass flow rate by the inverse of <code>dp_fric_of_m_flow</code> and its derivative with respect to the pressure loss: the inside of <code>dp_MFLOW_staticHead</code>, which needs the slope where it joins the two flow directions. The Reynolds number comes from <code>Re_of_fLDplusK_Re2</code>.</p>
</html>"));
end m_flow_of_dp_fric;
