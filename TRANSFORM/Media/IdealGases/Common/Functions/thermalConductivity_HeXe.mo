within TRANSFORM.Media.IdealGases.Common.Functions;
function thermalConductivity_HeXe "Thermal conductivity of helium-xenon mixtures at low pressure"
  extends Modelica.Icons.Function;
  input SI.Temperature T "Temperature";
  input SI.MoleFraction y_He "Mole fraction of helium";
  output SI.ThermalConductivity lambda "Thermal conductivity";
protected
  constant Real M_He=4.0026 "Molar mass of helium, g/mol";
  constant Real M_Xe=131.293 "Molar mass of xenon, g/mol";
  constant Real Ms[3]={M_He,2*M_He*M_Xe/(M_He + M_Xe),M_Xe} "Molar mass: helium, unlike pair, xenon";
  constant Real sigmas[3]={2.576,(2.576 + 4.055)/2,4.055} "Collision diameter, angstrom";
  constant SI.Temperature epsilons[3]={10.22,sqrt(10.22*229),229} "Potential depth over the Boltzmann constant";
  constant Real B=1.095 "Ratio B* of collision integrals of the unlike pair";
  constant Real c1=(M_He + M_Xe)^2/(4*M_He*M_Xe);
  constant Real c2=(M_He - M_Xe)^2/(M_He*M_Xe);
  constant Real c3=(12/5*B + 1)/12;
  Real y_Xe "Mole fraction of xenon";
  Real Ts "Reduced temperature";
  Real Omega "Collision integral for viscosity and conductivity";
  SI.ThermalConductivity lambdas[3] "First order: helium, unlike pair, xenon";
  Real A "Ratio A* of collision integrals of the unlike pair";
  Real U[3] "Terms for helium, unlike pair, xenon";
  Real ys[3] "Weights: helium, unlike pair, xenon";
  Real Z;
  Real f "Third-order over first-order conductivity";
algorithm
  y_Xe := 1 - y_He;
  for i in 1:3 loop
    Ts := T/epsilons[i];
    Omega := 1.16145*Ts^(-0.14874) + 0.52487*Modelica.Math.exp(-0.77320*Ts) + 2.16178*Modelica.Math.exp(-2.43787*Ts);
    lambdas[i] := 0.083224*sqrt(T/Ms[i])/(sigmas[i]^2*Omega);
  end for;
  A := 1.0805 + 0.0126*Modelica.Math.log(T/epsilons[2]);
  ys := {y_He^2,2*y_He*y_Xe,y_Xe^2};
  U := {4/15*A - c3*M_He/M_Xe + c2/2,
        4/15*A*c1*lambdas[2]^2/(lambdas[1]*lambdas[3]) - c3 - 5/(32*A)*(12/5*B - 5)*c2,
        4/15*A - c3*M_Xe/M_He + c2/2};
  Z := ys[1]*U[1] + ys[2]*(4/15*A*(c1*(lambdas[2]/lambdas[1] + lambdas[2]/lambdas[3]) - 1) - c3) + ys[3]*U[3];
  f := 1.00735 - 0.0823*y_He + 0.1128*y_He/(y_He + 0.2876);
  lambda := f*(1 + Z)/(ys[1]*(1 + U[1])/lambdas[1] + ys[2]*(1 + U[2])/lambdas[2] + ys[3]*(1 + U[3])/lambdas[3]);
  annotation (smoothOrder=2, Documentation(info="<html>
<p>Conductivity of a dilute mixture of helium and xenon, from the kinetic theory of monatomic gases with the Lennard-Jones potential. It covers any composition, the two pure gases included.</p>
<h4>Equations</h4>
<p>First-order relation of Hirschfelder for a binary mixture, times the correction of Singh for the higher orders, as given in [Johnson2006]. <code>Omega</code> is the relation of Neufeld used by <code>Modelica.Media.IdealGases</code>; <code>A</code>, <code>B</code> and the correction <code>f</code> reproduce the tables in [Johnson2006] within 0.6 % (<code>f</code>: values at 800 K).</p>
<h4>Assumptions and limits</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Quantity</th><th>Range</th><th>Source</th></tr>
<tr><td>Temperature, within 1 % of the tables of the source</td><td>400 to 1200 K</td><td>[Johnson2006]</td></tr>
<tr><td>Temperature, within 5 % of the correlation of data, pure helium and pure xenon within 7 % near 1300 K</td><td>300 to 1300 K</td><td>[Kestin1984]</td></tr>
</table>
<p>Above 1300 K the result is increasingly low, by about 10 % at 3300 K. The pressure must be low enough for an ideal gas.</p>
<h4>References</h4>
<p>[Johnson2006] Johnson, P. K. <i>A Method for Calculating Viscosity and Thermal Conductivity of a Helium-Xenon Gas Mixture</i>. NASA/CR-2006-214394, 2006.</p>
<p>[Kestin1984] Kestin, J., et al. Equilibrium and transport properties of the noble gases and their mixtures at low density. <i>Journal of Physical and Chemical Reference Data</i> 13, 229-303, 1984.</p>
</html>"));
end thermalConductivity_HeXe;
