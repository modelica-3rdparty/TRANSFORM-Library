within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
record precursorGroups_1_userDefined "1 group | User defined"
  extends PartialPrecursorGroup(
  extraPropertiesNames=TRANSFORM.Utilities.Strings.fillNumString(1,"PreGroup"));
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One precursor group without values: <code>alphas</code>, <code>Beta</code> and <code>lambdas</code> have to be entered. With one group <code>alphas = {1}</code>.</p>
<p>To replace several groups by one, use <code>lambdas = {1/sum(alphas_i/lambdas_i)}</code>, which keeps the number of precursors in steady state.</p>
</html>"));
end precursorGroups_1_userDefined;
