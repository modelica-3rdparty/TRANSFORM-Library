within TRANSFORM.Media.Solids.Copper;
package OFHC_RRR200 "Oxygen-free, high conductivity copper (OFHC) of Residual Resistivity Ratio = 200"
  import Poly =
  TRANSFORM.Media.Interfaces.Solids.Polynomials_Temp;

   extends TRANSFORM.Media.Interfaces.Solids.PartialSimpleAlloy_TableBased(
     mediumName="OFHC_RRR200",
     T_min=0,
     T_max=750,
     npolDensity=0,
     npolHeatCapacity=0,
     tableDensity=[298.15,8917],
     tableHeatCapacity=[298.15,385],
     tableConductivity=[50,1100; 55,911; 60,783; 70,625; 80,543; 90,498; 100,
         471; 125,434; 150,424; 200,411; 250,404; 300,399; 400,415; 500,431]);

  // Conductivity: a cubic spline through tableConductivity, held at the end points outside it.
  // The inherited degree-2 polynomial fit could not follow the steep rise below 100 K: it was
  // off by up to 318 W/(m.K) inside the table (296 instead of 399 at 300 K, 617 instead of 471
  // at 100 K).
  final constant Real x_lambda[:]=tableConductivity[:, 1] "Spline support points";
  final constant Real y_lambda[size(x_lambda, 1)]=tableConductivity[:, 2]
    "Spline support values";
  final constant Real d_lambda[size(x_lambda, 1)]=TRANSFORM.Math.splineDerivatives(
      x=x_lambda,
      y=y_lambda,
      ensureMonotonicity=false) "Spline derivatives at the support points";

  final constant Real tableResistivity[:,2]=[50,0.057; 55,0.076; 60,0.098; 70,0.15; 80,0.22; 90,
         0.29; 100,0.36; 125,0.54; 150,0.72; 200,1.06; 250,1.39; 300,1.73; 400,2.49;
         500,3.19]*[1,0;0,1e-8]
    "Electrical resistivity table [K, Ohm.m]";
  final constant Real x_rho[:]=tableResistivity[:, 1] "Spline support points";
  final constant Real y_rho[size(x_rho, 1)]=tableResistivity[:, 2] "Spline support values";
  final constant Real d_rho[size(x_rho, 1)]=TRANSFORM.Math.splineDerivatives(
      x=x_rho,
      y=y_rho,
      ensureMonotonicity=true) "Spline derivatives at the support points (data is monotone)";

  redeclare replaceable function thermalConductivity
    "Thermal conductivity: cubic spline through the table, held at its end points outside it"
    extends Modelica.Icons.Function;
    input ThermodynamicState state "Thermodynamic state record";
    output ThermalConductivity lambda "Thermal conductivity";
  algorithm
    lambda := TRANSFORM.Math.cspline(
        min(max(state.T, x_lambda[1]), x_lambda[end]),
        x_lambda,
        y_lambda,
        d_lambda);
    annotation (Inline=true);
  end thermalConductivity;

    redeclare function extends linearExpansionCoefficient
      "Linear expansion coefficient"
    algorithm
      alpha := 17.7e-6;
    end linearExpansionCoefficient;

    redeclare function extends electricalResistivity
      "Electrical resistivity: cubic spline through the table, held at its end points outside it"
    algorithm
      // The former degree-2 polynomial fit of this table was 41 % low at 50 K (0.033e-8 instead
      // of 0.057e-8 Ohm.m) and negative below 45 K.
      rho_e := TRANSFORM.Math.cspline(
          min(max(state.T, x_rho[1]), x_rho[end]),
          x_rho,
          y_rho,
          d_rho);
      annotation (Inline=true);
    end electricalResistivity;
  annotation (Documentation(info="<html>
<p>Oxygen-free copper of high conductivity with a residual resistivity ratio of 200, for conduction at low temperature.</p>
<ul>
<li><code>d = 8917</code> kg/m3 and <code>cp = 385</code> J/(kg.K), constant</li>
<li>Conductivity and electrical resistivity: spline through a table from 50 to 500 K, held at the last value outside it.</li>
<li><code>alpha = 17.7e-6</code> 1/K, linear expansion</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>Heat capacity: a value for room temperature. Copper has about 255 J/(kg.K) at 100 K and 96 at 50 K [NIST], so this package suits steady cases at low temperature, not transients.</li>
<li>Conductivity: from 60 to 300 K within 3 % of the values for ratios of 150 and 300 [NIST].</li>
<li>Above 300 K the table rises to 431 W/(m.K) at 500 K, where [IAEA2008] gives 386.</li>
</ul>
<h4>References</h4>
<p>[NIST] National Institute of Standards and Technology. <i>Cryogenic Material Properties: OFHC Copper</i>.</p>
<p>[IAEA2008] <i>Thermophysical Properties of Materials for Nuclear Engineering: A Tutorial and Collection of Data</i>. IAEA-THPH, 2008.</p>
</html>"));
end OFHC_RRR200;
