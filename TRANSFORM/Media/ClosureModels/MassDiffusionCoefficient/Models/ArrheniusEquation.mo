within TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models;
model ArrheniusEquation "Mass diffusion | Arrhenius | D_ab0*exp(-(Ea/(R*T))^beta)"
  extends PartialMassDiffusionCoefficient;
  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance, listed on the info page"
    annotation (Dialog(enable=use_RecordData));
  parameter SI.DiffusionCoefficient D_ab0=0 "Pre-exponential factor"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.DiffusionCoefficient D_abs0[nC]=fill(D_ab0, nC)
    "Pre-exponential factor of each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarEnergy Ea=0 "Activation energy"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarEnergy Eas[nC]=fill(Ea, nC) "Activation energy of each substance"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.MolarHeatCapacity R=Modelica.Constants.R
    "Universal gas constant";
  parameter Real beta=1.0 "Exponent of Ea/(R*T)";
  parameter Real betas[nC]=fill(beta, nC) "Exponent of Ea/(R*T) for each substance";
  TRANSFORM.Blocks.DataTable data(table=[9.3e-07,42000; 8.25e-07,49700;
        6.32e-07,47800; 1.7e-07,37600; 1.36e-07,37700; 4.62e-08,36800; 1.11e-07,
        37200; 1.43e-07,34400; 2.26e-07,29300; 7.43e-07,44100; 6.63e-07,44900;
        9e-05,270000; 2e-08,16000; 3e-08,4300; 1e-07,13200; 2e-07,49300; 7e-07,
        39500; 1e-06,38500; 8e-07,45300; 4e-08,22300; 9e-07,30100; 0.0006,
        103000; 6e-07,24700; 5.6e-08,23600; 3e-11,18300; 1e-15,0; 1e15,0])
                      "Coefficients, column 1 = D_ab0, column 2 = Ea [J/mol]"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation
  for i in 1:nC loop
    assert(
      use_RecordData or D_abs0[i] > 0,
      "The diffusion coefficient of substance " + String(i) + " is 0, so it does not diffuse. Enter D_ab0 or D_abs0, or set use_RecordData = true for the rows of data",
      AssertionLevel.warning);
  end for;
  if use_RecordData then
    for i in 1:nC loop
      D_abs[i] = data.table[iTable[i], 1]*exp(-(data.table[iTable[i], 2]/(R*T))^
        betas[i]);
    end for;
  else
    for i in 1:nC loop
      D_abs[i] = D_abs0[i]*exp(-(Eas[i]/(R*T))^betas[i]);
    end for;
  end if;
  annotation (
    defaultComponentName="massDiffusionCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion coefficient that depends on temperature by <code>D_abs = D_ab0*exp(-(Ea/(R*T))^beta)</code>. The exponent <code>beta</code> acts on the whole ratio <code>Ea/(R*T)</code>. With <code>use_RecordData = true</code>, <code>iTable</code> picks a row of the table below for each substance. The temperature range of the data is not checked.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Index</th><th>Substance and material</th><th>D_ab0 [m2/s]</th><th>Ea [J/mol]</th><th>Source</th></tr>
<tr><td>1</td><td>T2_LiFBeF2</td><td>9.3e-07</td><td>42000</td><td>[Stempien2015, Eq. 2.15, p. 74]</td></tr>
<tr><td>2</td><td>H2_304SS</td><td>8.25e-07</td><td>49700</td><td>[Tanabe1984]</td></tr>
<tr><td>3</td><td>H2_316SS</td><td>6.32e-07</td><td>47800</td><td>[Tanabe1984]</td></tr>
<tr><td>4</td><td>H2_YUS170</td><td>1.7e-07</td><td>37600</td><td>[Tanabe1984]</td></tr>
<tr><td>5</td><td>H2_Inconel600</td><td>1.36e-07</td><td>37700</td><td>[Tanabe1984]</td></tr>
<tr><td>6</td><td>H2_InconelX</td><td>4.62e-08</td><td>36800</td><td>[Tanabe1984]</td></tr>
<tr><td>7</td><td>H2_Nichrom</td><td>1.11e-07</td><td>37200</td><td>[Tanabe1984]</td></tr>
<tr><td>8</td><td>H2_Monel</td><td>1.43e-07</td><td>34400</td><td>[Tanabe1984]</td></tr>
<tr><td>9</td><td>H2_Cu</td><td>2.26e-07</td><td>29300</td><td>[Tanabe1984]</td></tr>
<tr><td>10</td><td>H2_Ni</td><td>7.43e-07</td><td>44100</td><td>[Tanabe1984]</td></tr>
<tr><td>11</td><td>H2_gammaFe</td><td>6.63e-07</td><td>44900</td><td>[Tanabe1984]</td></tr>
<tr><td>12</td><td>H2_Graphite</td><td>9e-05</td><td>270000</td><td>[Causey2012]</td></tr>
<tr><td>13</td><td>H2_Aluminum</td><td>2e-08</td><td>16000</td><td>[Causey2012]</td></tr>
<tr><td>14</td><td>H2_Vanadium</td><td>3e-08</td><td>4300</td><td>[Causey2012]</td></tr>
<tr><td>15</td><td>H2_RAFM_Steels</td><td>1e-07</td><td>13200</td><td>[Causey2012]</td></tr>
<tr><td>16</td><td>H2_Austenitic_StainlessSteel</td><td>2e-07</td><td>49300</td><td>[Causey2012]</td></tr>
<tr><td>17</td><td>H2_Nickel</td><td>7e-07</td><td>39500</td><td>[Causey2012]</td></tr>
<tr><td>18</td><td>H2_Copper</td><td>1e-06</td><td>38500</td><td>[Causey2012]</td></tr>
<tr><td>19</td><td>H2_Zirconium</td><td>8e-07</td><td>45300</td><td>[Causey2012]</td></tr>
<tr><td>20</td><td>H2_Molybdenum</td><td>4e-08</td><td>22300</td><td>[Causey2012]</td></tr>
<tr><td>21</td><td>H2_Silver</td><td>9e-07</td><td>30100</td><td>[Causey2012]</td></tr>
<tr><td>22</td><td>H2_Tungsten</td><td>0.0006</td><td>103000</td><td>[Causey2012]</td></tr>
<tr><td>23</td><td>H2_Platinum</td><td>6e-07</td><td>24700</td><td>[Causey2012]</td></tr>
<tr><td>24</td><td>H2_Gold</td><td>5.6e-08</td><td>23600</td><td>[Causey2012]</td></tr>
<tr><td>25</td><td>H2_Beryllium</td><td>3e-11</td><td>18300</td><td>[Causey2012]</td></tr>
<tr><td>26</td><td>Very Slow</td><td>1e-15</td><td>0</td><td>-</td></tr>
<tr><td>27</td><td>Very Fast</td><td>1e15</td><td>0</td><td>-</td></tr>
</table>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
<p>[Tanabe1984] Tanabe, T., Yamanishi, Y., Sawada, K. and Imoto, S. <i>Hydrogen Transport in Stainless Steels</i>. Journal of Nuclear Materials 122 &amp; 123, 1568-1572, 1984.</p>
<p>[Causey2012] Causey, R. A., Karnesky, R. A. and San Marchi, C. <i>Tritium Barriers and Tritium Diffusion in Fusion Reactors</i>. In: Konings, R. J. M. (Ed.), Comprehensive Nuclear Materials, chapter 4.16, 511-549. Elsevier, 2012.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/MassDiffusionCoefficient/Models/ArrheniusEquation.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end ArrheniusEquation;
