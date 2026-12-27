within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
model ExponentialTemperature_withT_reference
  "Henry's law | Exponential | kH0*exp(B*(T - T_reference))"
  extends PartialHenrysLawCoefficient;
  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance"
    annotation (Dialog(enable=use_RecordData));
  parameter SItf.HenrysLawCoefficient kH0=0 "Coefficient at T_reference"
    annotation (Dialog(enable=not use_RecordData));
  parameter SItf.HenrysLawCoefficient kHs0[nC]=fill(kH0, nC)
    "Coefficient of each substance at T_reference" annotation (Dialog(enable=not use_RecordData));
  parameter SI.LinearTemperatureCoefficient B=0 "Factor in the exponent"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.LinearTemperatureCoefficient Bs[nC]=fill(B, nC)
    "Factor in the exponent for each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.Temperature T_reference[nC] = fill(0,nC) "Temperature at which kHs = kH0, for each substance";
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
      kHs[i] = data.table[iTable[i], 1]*exp(data.table[iTable[i], 2]*(T-T_reference[i]));
    end for;
  else
    for i in 1:nC loop
      kHs[i] = kHs0[i]*exp(Bs[i]*(T-T_reference[i]));
    end for;
  end if;
  annotation (defaultComponentName="henrysLawCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Henry's law coefficient that depends on temperature by <code>kHs = kH0*exp(B*(T - T_reference))</code>, for a fit made from a reference temperature. <a href=\"modelica://TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models.ExponentialTemperature\">ExponentialTemperature</a> is the same without it, and its page lists the rows of the data table. These rows need <code>T_reference = 0</code>, the default.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/HenrysLawCoefficient/Models/ExponentialTemperature_withT_reference.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end ExponentialTemperature_withT_reference;
