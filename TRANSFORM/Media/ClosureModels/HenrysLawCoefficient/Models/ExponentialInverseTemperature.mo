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
  parameter SI.LinearTemperatureCoefficient B=0 "Factor in the exponent"
    annotation (Dialog(enable=not use_RecordData));
  parameter SI.LinearTemperatureCoefficient Bs[nC]=fill(B, nC)
    "Factor in the exponent for each substance" annotation (Dialog(enable=not use_RecordData));
  TRANSFORM.Blocks.DataTable data(table=[8.27273e-09,0.0042667; 0.00565,-0.0042991])
    "Coefficients, column 1 = kH0, column 2 = B"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
equation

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
<p>Henry's law coefficient that depends on temperature by <code>kHs = kH0*exp(B/T)</code>, with <code>T</code> in K.</p>
</html>"));
end ExponentialInverseTemperature;
