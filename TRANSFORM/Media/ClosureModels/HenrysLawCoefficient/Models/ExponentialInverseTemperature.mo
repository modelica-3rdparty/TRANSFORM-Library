within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
model ExponentialInverseTemperature
  "Henry's law | Inverse exponential | kH0*exp(B/T)"
  extends PartialHenrysLawCoefficient;

  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance, listed on the info page"
    annotation (Dialog(enable=use_RecordData));
  parameter SItf.HenrysLawCoefficient kH0=0 "Pre-exponential factor"
    annotation (Dialog(enable=not use_RecordData));
  parameter SItf.HenrysLawCoefficient kHs0[nC]=fill(kH0, nC)
    "Pre-exponential factor of each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.TemperatureDifference B=0 "Factor in the exponent"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.TemperatureDifference Bs[nC]=fill(B, nC)
    "Factor in the exponent for each substance" annotation (Dialog(enable=not use_RecordData));
  // Rows of ExponentialTemperature, kH0*exp(B*T), fitted at 800 and 1000 K
  TRANSFORM.Blocks.DataTable data(table=[1.79084e-05,-3413.36; 2.46214e-06,3439.28])
    "Coefficients, column 1 = kH0, column 2 = B in K"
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
        kHs[i] = data.table[iTable[i], 1]*exp(data.table[iTable[i], 2]/T);
      end for;
    else
      for i in 1:nC loop
        kHs[i] = kHs0[i]*exp(Bs[i]/T);
      end for;
    end if;

  annotation (
    defaultComponentName="henrysLawCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Henry's law coefficient that depends on temperature by <code>kHs = kH0*exp(B/T)</code>, with <code>T</code> and <code>B</code> in K. With <code>use_RecordData = true</code>, <code>iTable</code> picks a row of the table below for each substance.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Index</th><th>Substance and material</th><th>kH0 [mol/(m3.Pa)]</th><th>B [K]</th></tr>
<tr><td>1</td><td>H2_LiFBeF2_66_34</td><td>1.79084e-05</td><td>-3413.36</td></tr>
<tr><td>2</td><td>HF_LiFBeF2_66_34</td><td>2.46214e-06</td><td>3439.28</td></tr>
</table>
<p>The rows are not measured data for this form. They are fitted to the rows of <a href=\"modelica://TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models.ExponentialTemperature\">ExponentialTemperature</a>, <code>kH0*exp(B*T)</code>, and equal to them at 800 and 1000 K. Between these temperatures they differ by up to 5 %, at 700 K by -17 % (H2) and +20 % (HF), at 1100 K by -11 % and +12 %. For this data <code>ExponentialTemperature</code> is the better choice.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/HenrysLawCoefficient/Models/ExponentialInverseTemperature.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end ExponentialInverseTemperature;
