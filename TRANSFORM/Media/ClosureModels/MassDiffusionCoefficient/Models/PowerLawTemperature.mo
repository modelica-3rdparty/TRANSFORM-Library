within TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models;
model PowerLawTemperature "Mass diffusion | Power law | D_ab0*T^n"
  extends PartialMassDiffusionCoefficient;
  parameter Boolean use_RecordData=false "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance, listed on the info page"
    annotation (Dialog(enable=use_RecordData));
  parameter SI.DiffusionCoefficient D_ab0=0 "Factor on T^n"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.DiffusionCoefficient D_abs0[nC]=fill(D_ab0, nC)
    "Factor on T^n for each substance" annotation (Dialog(enable=not use_RecordData));
  parameter Real n=0 "Exponent of the temperature"
    annotation (Dialog(enable=not use_RecordData));
  parameter Real ns[nC]=fill(n, nC) "Exponent of the temperature for each substance"
    annotation (Dialog(enable=not use_RecordData));
  TRANSFORM.Blocks.DataTable data(table=[6.4854e-26,5.7227])
    "Coefficients, column 1 = D_ab0, column 2 = n"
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
      D_abs[i] = data.table[iTable[i], 1]*T^data.table[iTable[i], 2];
    end for;
  else
    for i in 1:nC loop
      D_abs[i] = D_abs0[i]*T^ns[i];
    end for;
  end if;
  annotation (defaultComponentName = "massDiffusionCoeff",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Diffusion coefficient that depends on temperature by <code>D_abs = D_abs0*T^ns</code>, with <code>T</code> in K. With <code>use_RecordData = true</code>, <code>iTable</code> picks a row of the table below for each substance. The temperature range of the data is not checked.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Index</th><th>Substance and material</th><th>D_abs0 [m2/s]</th><th>ns</th><th>Source</th></tr>
<tr><td>1</td><td>TF_LiFBeF2</td><td>6.4854e-26</td><td>5.7227</td><td>[Stempien2015, Eq. 2.15, p. 74]</td></tr>
</table>
<h4>References</h4>
<p>[Stempien2015] Stempien, J. D. <i>Tritium Transport, Corrosion, and Fuel Performance Modeling in the Fluoride Salt-Cooled High-Temperature Reactor (FHR)</i>. PhD thesis, Massachusetts Institute of Technology, 2015. http://hdl.handle.net/1721.1/103727.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ClosureModels/MassDiffusionCoefficient/Models/PowerLawTemperature.html\">Solubility and diffusion of gases in liquids and metals</a> (web page).</p>
</html>"));
end PowerLawTemperature;
