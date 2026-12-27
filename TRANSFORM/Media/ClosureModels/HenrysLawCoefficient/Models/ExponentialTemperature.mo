within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
model ExponentialTemperature
  "Henry's law | Exponential | kH0*exp(B*T)"
  extends PartialHenrysLawCoefficient;

  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance, listed on the info page"
    annotation (Dialog(enable=use_RecordData));
  parameter SItf.HenrysLawCoefficient kH0=0 "Pre-exponential factor"
    annotation (Dialog(enable=not use_RecordData));
  parameter SItf.HenrysLawCoefficient kHs0[nC]=fill(kH0, nC)
    "Pre-exponential factor of each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.LinearTemperatureCoefficient B=0 "Factor in the exponent"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.LinearTemperatureCoefficient Bs[nC]=fill(B, nC)
    "Factor in the exponent for each substance" annotation (Dialog(enable=not use_RecordData));
  TRANSFORM.Blocks.DataTable data(table=[8.27273e-09,0.0042667; 0.00565,-0.0042991])
    "Coefficients, column 1 = kH0, column 2 = B"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation
  for i in 1:nC loop
    assert(
      use_RecordData or kHs0[i] > 0,
      "The Henry's law coefficient of substance " + String(i) + " is 0, so it does not dissolve. Enter kH0 or kHs0, or set use_RecordData = true for the rows of data",
      AssertionLevel.warning);
  end for;

    if use_RecordData then
      for i in 1:nC loop
        kHs[i] = data.table[iTable[i], 1]*exp(data.table[iTable[i], 2]*T);
      end for;
    else
      for i in 1:nC loop
        kHs[i] = kHs0[i]*exp(Bs[i]*T);
      end for;
    end if;

  annotation (
    defaultComponentName="henrysLawCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Henry's law coefficient that depends on temperature by <code>kHs = kH0*exp(B*T)</code>, with <code>T</code> in K. With <code>use_RecordData = true</code>, <code>iTable</code> picks a row of the table below for each substance. The temperature range of the data is not checked.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Index</th><th>Substance and material</th><th>kH0 [mol/(m3.Pa)]</th><th>B [1/K]</th><th>Source</th></tr>
<tr><td>1</td><td>H2_LiFBeF2_66_34</td><td>8.27273e-09</td><td>0.0042667</td><td>[Stempien2015, Eq. 2.13, p. 72], converted to K</td></tr>
<tr><td>2</td><td>HF_LiFBeF2_66_34</td><td>0.00565</td><td>-0.0042991</td><td>[Stempien2015, Eq. 2.12, p. 72], converted to K</td></tr>
</table>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/HenrysLawCoefficient/Models/ExponentialTemperature.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end ExponentialTemperature;
