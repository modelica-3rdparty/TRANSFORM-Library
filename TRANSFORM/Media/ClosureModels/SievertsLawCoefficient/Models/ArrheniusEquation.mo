within TRANSFORM.Media.ClosureModels.SievertsLawCoefficient.Models;
model ArrheniusEquation "Sieverts' law | Arrhenius | kS0*exp(-(deltaH/(R*T))^beta)"
  extends PartialSievertsLawCoefficient;
  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance, listed on the info page"
    annotation (Dialog(enable=use_RecordData));
  parameter Real kS0=0 "Pre-exponential factor [mol/(m3.Pa^0.5)]"
    annotation (Dialog(enable=not use_RecordData));
  parameter Real kSs0[nC]=fill(kS0, nC) "Pre-exponential factor of each substance [mol/(m3.Pa^0.5)]"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarEnergy deltaH=0 "Heat of solution"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarEnergy deltaHs[nC]=fill(deltaH, nC)
    "Heat of solution of each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarHeatCapacity R=Modelica.Constants.R
    "Universal gas constant";
  parameter Real beta=1.0 "Exponent of deltaH/(R*T)";
  parameter Real betas[nC]=fill(beta, nC) "Exponent of deltaH/(R*T) for each substance";
  TRANSFORM.Blocks.DataTable data(table=[0.758,15700; 0.427,13900; 7.59,26700;
        1.98,28500; 0.517,17500; 1.98,23100; 1.84,17200; 0.137,31200; 0.4765,
        10700; 0.955,26700; 0.019,-19200; 0.0232,39700; 0.138,-29000; 0.436,
        28600; 0.266,6900; 0.564,15800; 0.792,38900; 0.43,-49500; 3.3,37400;
        0.258,56700; 1.49,101000; 0.207,46000; 77.9,99400; 0.0189,16800; 5900,
        96600; 1,0])
    "Coefficients, column 1 = kS0, column 2 = deltaH [J/mol]"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation
  for i in 1:nC loop
    assert(
      use_RecordData or kSs0[i] > 0,
      "The Sieverts' law coefficient of substance " + String(i) + " is 0, so it does not dissolve. Enter kS0 or kSs0, or set use_RecordData = true for the rows of data",
      AssertionLevel.warning);
  end for;
  if use_RecordData then
    for i in 1:nC loop
      kSs[i] = data.table[iTable[i], 1]*exp(-(data.table[iTable[i], 2]/(R*T))^
        betas[i]);
    end for;
  else
    for i in 1:nC loop
      kSs[i] = kSs0[i]*exp(-(deltaHs[i]/(R*T))^betas[i]);
    end for;
  end if;
  annotation (defaultComponentName="sievertsLawCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Sieverts' law coefficient that depends on temperature by <code>kSs = kS0*exp(-(deltaH/(R*T))^beta)</code>. The exponent <code>beta</code> acts on the whole ratio <code>deltaH/(R*T)</code>. With <code>use_RecordData = true</code>, <code>iTable</code> picks a row of the table below for each substance. The temperature range of the data is not checked.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Index</th><th>Substance and material</th><th>kS0 [mol/(m3.Pa^0.5)]</th><th>deltaH [J/mol]</th><th>Source</th></tr>
<tr><td>1</td><td>H2_304SS</td><td>0.758</td><td>15700</td><td>[Tanabe1984]</td></tr>
<tr><td>2</td><td>H2_316SS</td><td>0.427</td><td>13900</td><td>[Tanabe1984]</td></tr>
<tr><td>3</td><td>H2_YUS170</td><td>7.59</td><td>26700</td><td>[Tanabe1984]</td></tr>
<tr><td>4</td><td>H2_Inconel600</td><td>1.98</td><td>28500</td><td>[Tanabe1984]</td></tr>
<tr><td>5</td><td>H2_InconelX</td><td>0.517</td><td>17500</td><td>[Tanabe1984]</td></tr>
<tr><td>6</td><td>H2_Nichrom</td><td>1.98</td><td>23100</td><td>[Tanabe1984]</td></tr>
<tr><td>7</td><td>H2_Monel</td><td>1.84</td><td>17200</td><td>[Tanabe1984]</td></tr>
<tr><td>8</td><td>H2_Cu</td><td>0.137</td><td>31200</td><td>[Tanabe1984]</td></tr>
<tr><td>9</td><td>H2_Ni</td><td>0.4765</td><td>10700</td><td>[Yamanishi1983, Tables 2 and 3]</td></tr>
<tr><td>10</td><td>H2_gammaFe</td><td>0.955</td><td>26700</td><td>[Tanabe1984]</td></tr>
<tr><td>11</td><td>H2_Graphite</td><td>0.019</td><td>-19200</td><td>[Causey2012]</td></tr>
<tr><td>12</td><td>H2_Aluminum</td><td>0.0232</td><td>39700</td><td>[Causey2012]</td></tr>
<tr><td>13</td><td>H2_Vanadium</td><td>0.138</td><td>-29000</td><td>Veleckis and Edwards (1969), quoted in [Fuerst2025, Table II]</td></tr>
<tr><td>14</td><td>H2_RAFM_Steels</td><td>0.436</td><td>28600</td><td>[Causey2012]</td></tr>
<tr><td>15</td><td>H2_Austenitic_StainlessSteel</td><td>0.266</td><td>6900</td><td>[Causey2012]</td></tr>
<tr><td>16</td><td>H2_Nickel</td><td>0.564</td><td>15800</td><td>[Causey2012]</td></tr>
<tr><td>17</td><td>H2_Copper</td><td>0.792</td><td>38900</td><td>[Causey2012]</td></tr>
<tr><td>18</td><td>H2_Zirconium</td><td>0.43</td><td>-49500</td><td>[Kearns1967]</td></tr>
<tr><td>19</td><td>H2_Molybdenum</td><td>3.3</td><td>37400</td><td>[Causey2012]</td></tr>
<tr><td>20</td><td>H2_Silver</td><td>0.258</td><td>56700</td><td>[Causey2012]</td></tr>
<tr><td>21</td><td>H2_Tungsten</td><td>1.49</td><td>101000</td><td>[Causey2012]</td></tr>
<tr><td>22</td><td>H2_Platinum</td><td>0.207</td><td>46000</td><td>[Causey2012]</td></tr>
<tr><td>23</td><td>H2_Gold</td><td>77.9</td><td>99400</td><td>[Causey2012]</td></tr>
<tr><td>24</td><td>H2_Beryllium_a</td><td>0.0189</td><td>16800</td><td>[Causey2012]</td></tr>
<tr><td>25</td><td>H2_Beryllium_b</td><td>5900</td><td>96600</td><td>[Causey2012]</td></tr>
<tr><td>26</td><td>Constant</td><td>1</td><td>0</td><td>-</td></tr>
</table>
<p><code>kS0</code> counts moles of H2, not of atoms.</p>
<p>Row 9 is the ratio of the permeability and the diffusivity in the source, which gives 0.953 and writes mol without saying whether molecules or atoms are meant. It is read as atoms: the permeability then agrees within 6 % with [Louthan1975] from 600 to 1200 K, and <code>kS0</code> is half of it. At 1000 K the row is 1.6 times row 16.</p>
<p>Row 12 gives 2.6e-6 mol/(m3.MPa^0.5) at 298 K. The largest of the values reviewed in [SanMarchi2007] is about 2.5e-6; others are much smaller.</p>
<p>Row 13: hydrogen in vanadium does not follow Sieverts' law exactly. In the measurements of [Charlot1972, Figure 5] from 1073 to 1273 K the coefficient rises with the content. Row 13 fits them within about 20 % up to 10 ppm of hydrogen by weight and is 35 to 40 % too low at 50 to 185 ppm.</p>
<p>Row 18 is for alpha zirconium without hydrides, from 602 to 1069 K. It agrees within 15 % with [Douglas1963, Eq. 71] from 820 to 1069 K and is 20 to 35 % lower from 650 to 750 K.</p>
<h4>References</h4>
<p>[Tanabe1984] Tanabe, T., Yamanishi, Y., Sawada, K. and Imoto, S. <i>Hydrogen Transport in Stainless Steels</i>. Journal of Nuclear Materials 122 &amp; 123, 1568-1572, 1984.</p>
<p>[Causey2012] Causey, R. A., Karnesky, R. A. and San Marchi, C. <i>Tritium Barriers and Tritium Diffusion in Fusion Reactors</i>. In: Konings, R. J. M. (Ed.), Comprehensive Nuclear Materials, chapter 4.16, 511-549. Elsevier, 2012.</p>
<p>[Charlot1972] Charlot, L. A., Johnson, A. B. and Westerman, R. E. <i>Solubilities and Diffusivities of Hydrogen Isotopes in Niobium, Niobium-Zirconium Alloys, and Vanadium at High Temperatures</i>. BNWL-SA-4473, 1972. https://doi.org/10.2172/4573375.</p>
<p>[Fuerst2025] Fuerst, T. F. et al. <i>Deuterium Extraction from Helium with a Vanadium Vacuum Permeator: Commissioning of the Tritium Extraction eXperiment</i>. INL/JOU-24-80797, 2025. https://www.osti.gov/biblio/3017295.</p>
<p>[Yamanishi1983] Yamanishi, Y., Tanabe, T. and Imoto, S. <i>Hydrogen Permeation and Diffusion through Pure Fe, Pure Ni and Fe-Ni Alloys</i>. Transactions of the Japan Institute of Metals 24 (1), 49-58, 1983.</p>
<p>[Louthan1975] Louthan, M. R., Donovan, J. A. and Caskey, G. R. <i>Hydrogen diffusion and trapping in nickel</i>. Acta Metallurgica 23, 745-749, 1975 (relation of the permeability in the abstract). https://doi.org/10.1016/0001-6160(75)90057-7.</p>
<p>[Kearns1967] Kearns, J. J. <i>Terminal solubility and partitioning of hydrogen in the alpha phase of zirconium, Zircaloy-2 and Zircaloy-4</i>. Journal of Nuclear Materials 22, 292-303, 1967 (relation of pressure and content in the abstract). https://doi.org/10.1016/0022-3115(67)90047-5.</p>
<p>[Douglas1963] Douglas, T. B. <i>High-Temperature Thermodynamic Functions for Zirconium and Unsaturated Zirconium Hydrides</i>. Journal of Research of the National Bureau of Standards 67A, 403-426, 1963.</p>
<p>[SanMarchi2007] San Marchi, C. <i>Technical Reference on Hydrogen Compatibility of Materials: Aluminum Alloys, Non-Heat Treatable Alloys: Pure Aluminum (code 3001)</i>. SAND2007-0458P, 2007. https://www.osti.gov/biblio/1724464.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/SievertsLawCoefficient/Models/ArrheniusEquation.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end ArrheniusEquation;
