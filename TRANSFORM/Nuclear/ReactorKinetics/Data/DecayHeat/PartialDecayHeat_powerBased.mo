within TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat;
partial record PartialDecayHeat_powerBased "Base class for decay heat group records"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("",0) "Names of decay heat groups";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of decay heat groups";
  constant Real C_nominal[nC]=fill(1e14, nC) "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  // Data
  parameter SItf.InverseTime[nC] lambdas "Decay constants for each decay heat group";
  parameter SItf.NonDim efs[nC]
    "Fraction of fission power into each decay heat group";
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for decay heat described by groups that take their energy from the fission power. Each group stores energy <code>E</code>:</p>
<p><code>der(E) = efs*Q_fission - lambdas*E</code></p>
<p>and gives off the power <code>lambdas*E</code>. After long operation at constant power the groups together give <code>sum(efs)*Q_fission</code>.</p>
</html>"));
end PartialDecayHeat_powerBased;
