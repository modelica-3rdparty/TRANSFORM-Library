within TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models;
model ExponentialInverseTemperature
  "Henry's law | Inverse exponential | kH0*exp(B/T)"
  extends PartialHenrysLawCoefficient;

  parameter Boolean use_RecordData=true "= true to use rows of data, false to enter coefficients";
  parameter Integer iTable[nC]=fill(1, nC)
    "Row of data for each substance"
    annotation (Dialog(enable=use_RecordData));
  parameter SItf.HenrysLawCoefficient kH0=0 "Pre-exponential factor"
    annotation (Dialog(enable=not use_RecordData));
  parameter SItf.HenrysLawCoefficient kHs0[nC]=fill(kH0, nC)
    "Pre-exponential factor of each substance" annotation (Dialog(enable=not use_RecordData));
  parameter SI.TemperatureDifference B=0 "Factor in the exponent"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.TemperatureDifference Bs[nC]=fill(B, nC)
    "Factor in the exponent for each substance" annotation (Dialog(enable=not use_RecordData));
  TRANSFORM.Blocks.DataTable data
    "Coefficients, column 1 = kH0, column 2 = B in K; no data are given"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation

    if use_RecordData then
      for i in 1:nC loop
        assert(iTable[i] <= size(data.table, 1),
          "Row iTable[i] is not in data.table: give the rows in data(table=[kH0,B; ...]), or set use_RecordData = false and give kH0 and B");
        kHs[i] = if iTable[i] <= size(data.table, 1) then data.table[iTable[i], 1]*exp(data.table[iTable[i], 2]/T) else 0;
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
<p>Henry's law coefficient that depends on temperature by <code>kHs = kH0*exp(B/T)</code>, with <code>T</code> and <code>B</code> in K. It comes without data: either give the rows in <code>data(table=[kH0,B; ...])</code>, which <code>iTable</code> picks from, or set <code>use_RecordData = false</code> and give <code>kH0</code> and <code>B</code>. <a href=\"modelica://TRANSFORM.Media.ClosureModels.HenrysLawCoefficient.Models.ExponentialTemperature\">ExponentialTemperature</a> has data for the form <code>exp(B*T)</code>, whose <code>B</code> is in 1/K and does not fit here.</p>
</html>"));
end ExponentialInverseTemperature;
