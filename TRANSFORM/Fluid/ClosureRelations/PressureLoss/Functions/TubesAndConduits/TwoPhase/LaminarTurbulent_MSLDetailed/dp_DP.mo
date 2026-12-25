within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed;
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
  Real roughness = 0.5*(IN_con.roughness_a+IN_con.roughness_b)
    "Average height of surface asperities";
  Real Delta = roughness/diameter "Relative roughness";
  SI.ReynoldsNumber Re1=min(745*Math.exp(if Delta <= 0.0065
       then 1 else 0.0065/Delta), IN_con.Re_turbulent)
    "Re leaving laminar curve";
  SI.ReynoldsNumber Re2=IN_con.Re_turbulent "Re entering turbulent curve";
  SI.DynamicViscosity mu "Upstream viscosity of the mixture";
  SI.Density rho "Upstream density of the mixture";
  SI.ReynoldsNumber Re "Reynolds number";
  Real lambda2 "Modified friction coefficient (= lambda*Re^2)";
  function interpolateInRegion2
     input SI.ReynoldsNumber Re;
     input SI.ReynoldsNumber Re1;
     input SI.ReynoldsNumber Re2;
     input Real Delta;
     output Real lambda2;
    // point lg(lambda2(Re1)) with derivative at lg(Re1)
  protected
    Real x1 = Math.log10(Re1);
    Real y1 = Math.log10(64*Re1);
    Real yd1=1;
    // Point lg(lambda2(Re2)) with derivative at lg(Re2)
    Real aux1=(0.5/Math.log(10))*5.74*0.9;
    Real aux2=Delta/3.7 + 5.74/Re2^0.9;
    Real aux3=Math.log10(aux2);
    Real L2=0.25*(Re2/aux3)^2;
    Real aux4=2.51/sqrt(L2) + 0.27*Delta;
    Real aux5=-2*sqrt(L2)*Math.log10(aux4);
    Real x2 =  Math.log10(Re2);
    Real y2 =  Math.log10(L2);
    Real yd2 = 2 + 4*aux1/(aux2*aux3*(Re2)^0.9);
    // Constants: Cubic polynomial between lg(Re1) and lg(Re2)
    Real diff_x=x2 - x1;
    Real m=(y2 - y1)/diff_x;
    Real c2=(3*m - 2*yd1 - yd2)/diff_x;
    Real c3=(yd1 + yd2 - 2*m)/(diff_x*diff_x);
    Real dx;
  algorithm
     dx := Math.log10(Re/Re1);
     lambda2 := 64*Re1*(Re/Re1)^(1 + dx*(c2 + dx*c3));
     annotation(smoothOrder=1);
  end interpolateInRegion2;
algorithm
  // Determine upstream density and upstream viscosity
  if m_flow >= 0 then
    rho := IN_var.rho_a;
    mu  := IN_var.mu_a;
  else
    rho := IN_var.rho_b;
    mu  := IN_var.mu_b;
  end if;
  // Determine Re, lambda2 and pressure drop
  Re := diameter*abs(m_flow)/(crossArea*mu);
  lambda2 := if Re <= Re1 then 64*Re else
            (if Re >= Re2 then 0.25*(Re/Math.log10(Delta/3.7 + 5.74/Re^0.9))^2 else
             interpolateInRegion2(Re, Re1, Re2, Delta));
  DP :=IN_con.length*mu*mu/(2*rho*diameter*diameter*diameter)*
       (if m_flow >= 0 then lambda2 else -lambda2);
          annotation (smoothOrder=1, Documentation(info="<html>
<p>Friction pressure loss of a pipe from the mass flow rate, for laminar and turbulent flow in smooth and rough pipes, without static head. Homogeneous two-phase flow: the same calculation as <code>SinglePhase.LaminarTurbulent_MSLDetailed</code> with the density and viscosity of the mixture, so the density counts once and no two-phase multiplier belongs to the result. <code>dp_MFLOW</code> gives the flow from the pressure loss.</p>
<h4>Equations</h4>
<pre>DP = lambda*length/D*m_flow*abs(m_flow)/(2*rho*A^2)
Re = abs(m_flow)*D/(A*mu)
lambda = 64/Re                                                 laminar
lambda = 0.25/log10(roughness/(3.7*D) + 5.74/Re^0.9)^2         turbulent [Swamee1976]</pre>
<p><code>rho</code> and <code>mu</code> are the density and viscosity of the mixture at the port the fluid comes from. Flow is laminar up to <code>Re = 745*exp(min(1, 0.0065*D/roughness))</code> and turbulent from <code>Re_turbulent</code> on. In between, a cubic polynomial in the logarithms joins the two.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The mixture properties are <code>rho_a</code>, <code>rho_b</code>, <code>mu_a</code> and <code>mu_b</code>; the saturation properties and the qualities are not used.</li>
<li>The turbulent friction factor is within about 3 % of the Colebrook-White equation for a relative roughness of up to 0.05.</li>
<li>The laminar factor of 64 is that of a circular pipe. For other sections, a hydraulic diameter with the true area gives turbulent friction only.</li>
</ul>
<h4>References</h4>
<p>[Swamee1976] Swamee, P. K. and Jain, A. K. <i>Explicit equations for pipe-flow problems</i>. Journal of the Hydraulics Division, ASCE 102(5), 657-664, 1976.</p>
</html>"));
end dp_DP;
