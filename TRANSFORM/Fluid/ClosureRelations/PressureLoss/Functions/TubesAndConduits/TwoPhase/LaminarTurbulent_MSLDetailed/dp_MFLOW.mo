within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.TwoPhase.LaminarTurbulent_MSLDetailed;
function dp_MFLOW "Mass flow rate as a function of pressure drop"
  import Modelica.Constants.pi;
  import Modelica.Math;
  extends Modelica.Icons.Function;
  //input records
  input dp_IN_con IN_con "Geometry and constants of the friction relation"
    annotation (Dialog(group="Constant inputs"));
  input dp_IN_var IN_var "Fluid properties at both ports"
    annotation (Dialog(group="Variable inputs"));
  input SI.Pressure dp "Pressure loss"
    annotation (Dialog(group="Input"));
  input SI.AbsolutePressure dp_small=1
    "Not used; friction is smooth through zero flow";
  //Outputs
  output SI.MassFlowRate M_FLOW "Mass flow rate from port_a to port_b";
protected
  Real diameter = 0.5*(IN_con.diameter_a+IN_con.diameter_b) "Average diameter";
  Real crossArea = 0.5*(IN_con.crossArea_a+IN_con.crossArea_b)
    "Average cross area";
  Real roughness = 0.5*(IN_con.roughness_a+IN_con.roughness_b)
    "Average height of surface asperities";
    Real Delta = roughness/diameter "Relative roughness";
    SI.ReynoldsNumber Re1=min((745*Math.exp(if Delta <= 0.0065
         then 1 else 0.0065/Delta))^0.97, IN_con.Re_turbulent)
    "Re leaving laminar curve";
    SI.ReynoldsNumber Re2=IN_con.Re_turbulent "Re entering turbulent curve";
    SI.DynamicViscosity mu "Upstream viscosity of the mixture";
    SI.Density rho "Upstream density of the mixture";
    SI.ReynoldsNumber Re "Reynolds number";
    Real lambda2 "Modified friction coefficient (= lambda*Re^2)";
    function interpolateInRegion2
       input Real Re_turbulent;
       input SI.ReynoldsNumber Re1;
       input SI.ReynoldsNumber Re2;
       input Real Delta;
       input Real lambda2;
       output SI.ReynoldsNumber Re;
      // point lg(lambda2(Re1)) with derivative at lg(Re1)
  protected
      Real x1=Math.log10(64*Re1);
      Real y1=Math.log10(Re1);
      Real yd1=1;
      // Point lg(lambda2(Re2)) with derivative at lg(Re2)
      Real aux1=(0.5/Math.log(10))*5.74*0.9;
      Real aux2=Delta/3.7 + 5.74/Re2^0.9;
      Real aux3=Math.log10(aux2);
      Real L2=0.25*(Re2/aux3)^2;
      Real aux4=2.51/sqrt(L2) + 0.27*Delta;
      Real aux5=-2*sqrt(L2)*Math.log10(aux4);
      Real x2=Math.log10(L2);
      Real y2=Math.log10(aux5);
      Real yd2=0.5 + (2.51/Math.log(10))/(aux5*aux4);
      // Constants: Cubic polynomial between lg(Re1) and lg(Re2)
      Real diff_x=x2 - x1;
      Real m=(y2 - y1)/diff_x;
      Real c2=(3*m - 2*yd1 - yd2)/diff_x;
      Real c3=(yd1 + yd2 - 2*m)/(diff_x*diff_x);
      Real lambda2_1=64*Re1;
      Real dx;
    algorithm
       dx := Math.log10(lambda2/lambda2_1);
       Re := Re1*(lambda2/lambda2_1)^(1 + dx*(c2 + dx*c3));
       annotation(smoothOrder=1);
    end interpolateInRegion2;
algorithm
    // Determine upstream density, upstream viscosity, and lambda2
  if dp >= 0 then
    rho := IN_var.rho_a;
    mu  := IN_var.mu_a;
  else
    rho := IN_var.rho_b;
    mu  := IN_var.mu_b;
  end if;
    lambda2 := abs(dp)*2*diameter*diameter*diameter*rho/(IN_con.length*mu*mu);
    // Determine Re under the assumption of laminar flow
    Re := lambda2/64;
    // Modify Re, if turbulent flow
    if Re > Re1 then
       Re :=-2*sqrt(lambda2)*Math.log10(2.51/sqrt(lambda2) + 0.27*Delta);
       if Re < Re2 then
          Re := interpolateInRegion2(Re, Re1, Re2, Delta, lambda2);
       end if;
    end if;
    // Determine mass flow rate
    M_FLOW := crossArea/diameter*mu*(if dp >= 0 then Re else -Re);
            annotation (smoothOrder=1, Documentation(info="<html>
<p>Mass flow rate of a pipe from its friction pressure loss, for laminar and turbulent flow in smooth and rough pipes, without static head. Homogeneous two-phase flow: the same calculation as <code>SinglePhase.LaminarTurbulent_MSLDetailed</code> with the density and viscosity of the mixture, so the density counts once and no two-phase multiplier belongs to the result.</p>
<h4>Equations</h4>
<pre>lambda2 = 2*rho*D^3*abs(dp)/(length*mu^2)                              = lambda*Re^2
Re = lambda2/64                                                        laminar
Re = -2*sqrt(lambda2)*log10(2.51/sqrt(lambda2) + 0.27*roughness/D)     turbulent [Colebrook1939]
M_FLOW = A*mu/D*Re, with the sign of dp</pre>
<p><code>rho</code> and <code>mu</code> are the density and viscosity of the mixture at the port the fluid comes from. Below <code>Re_turbulent</code> a cubic polynomial in the logarithms joins the two.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The mixture properties are <code>rho_a</code>, <code>rho_b</code>, <code>mu_a</code> and <code>mu_b</code>; the saturation properties and the qualities are not used.</li>
<li>It inverts <code>dp_DP</code> exactly in laminar flow only. The two use different equations for turbulent flow and different joins, so the flow differs by about 1 to 2 % in turbulent flow and by several percent near the transition.</li>
<li>The laminar factor of 64 is that of a circular pipe. For other sections, a hydraulic diameter with the true area gives turbulent friction only.</li>
</ul>
<h4>References</h4>
<p>[Colebrook1939] Colebrook, C. F. <i>Turbulent flow in pipes, with particular reference to the transition region between the smooth and rough pipe laws</i>. Journal of the Institution of Civil Engineers 11, 133-156, 1939.</p>
</html>"));
end dp_MFLOW;
