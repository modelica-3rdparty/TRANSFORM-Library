within TRANSFORM.Media.Fluids.Sodium;
package Sodium_Incompressible "Sodium | Incompressible"
  extends Modelica.Media.Incompressible.TableBased(
  T_default=673.15,
  npol=1,
  npolViscosity=3,
    mediumName="Sodium: Incompressible",
    MM_const=0.02298976928,
    T_min=273.15,
    T_max=1600,
    TinK=true,
    T0=273.15,
    tableDensity= [400,919.270700382029; 510,894.749847221324;
        620,869.881240419558; 730,844.633935129612; 840,818.972105275475; 950,792.85389235779;
        1060,766.229879724843; 1170,739.041031650064; 1280,711.215848143479; 1390,
        682.666336612332; 1500,653.28213695278],
    tableHeatCapacity=[400,1371.59642212103; 510,1330.10882636904;
        620,1295.92158276118; 730,1270.95754009594; 840,1255.95467003723; 950,1251.21267888756;
        1060,1256.83660163159; 1170,1272.86076088577; 1280,1299.34805204984; 1390,
        1336.48788993548; 1500,1384.70928828653],
    tableConductivity=[400,87.224272; 510,79.420329458; 620,
        72.514394224; 730,66.411896086; 840,61.018264832; 950,56.23893025; 1060,
        51.979322128; 1170,48.144870254; 1280,44.641004416; 1390,41.373154402; 1500,
        38.24675],
    tableViscosity=[400,0.000599188590151776; 510,0.000403091718772527;
        620,0.000307399608124831; 730,0.000251683212281201; 840,0.000215450007462544;
        950,0.000190045783652517; 1060,0.000171241394099074; 1170,0.000156742806230198;
        1280,0.000145204216822729; 1390,0.000135786434220139; 1500,0.000127939981840873],
    tableVaporPressure=[400,0.000180148926728154; 510,0.146178655003336;
        620,10.8142179680651; 730,215.952980163263; 840,1950.44032194506; 950,10507.1195722124;
        1060,39682.7097921993; 1170,116203.15925603; 1280,281833.767938015; 1390,
        592225.167743765; 1500,1113019.69603523]);

  redeclare function extends molarMass "Return the molar mass of the medium"
  algorithm
    MM := MM_const;
  end molarMass;

  redeclare replaceable function massFraction "Return independent mass fractions (if any)"
    extends Modelica.Icons.Function;
    input ThermodynamicState state "Thermodynamic state record";
    output MassFraction Xi[nXi] "Independent mass fractions";
  algorithm
    Xi := fill(0,0);
  end massFraction;

    annotation (Documentation(info="<html>
<p>Liquid sodium whose density depends on the temperature only. Straight lines are fitted to tables of density, heat capacity and conductivity from 400 to 1500 K, and one for the logarithm of the viscosity over 1/T. The enthalpy is the integral of the heat capacity.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The lines miss the tables by up to 1 % (density), 6 % (heat capacity and viscosity) and 9 % (conductivity).</li>
<li>Below 273.15 K and above 1600 K the run stops with a message. Sodium melts at 371 K; the medium does not know it.</li>
</ul>
<p>Units of the tables: K, kg/m3, J/(kg.K), Pa.s, W/(m.K).</p>
<h4>References</h4>
<p>[Fink1995] Fink, J. K. and Leibowitz, L. <i>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</i>. ANL/RE-95/2, 1995.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/Fluids/Sodium/Sodium_Incompressible.html\">Liquid sodium, sodium-potassium and lead-lithium</a> (web page).</p>
</html>"));
end Sodium_Incompressible;
