within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
record precursorGroups_6_TRACEdefault
  "6 groups | TRACE Manual Table 9-1, shortest-lived first"
  extends PartialPrecursorGroup(
  extraPropertiesNames=TRANSFORM.Utilities.Strings.fillNumString(6,"PreGroup"),
  C_nominal=fill(1e14, nC),
  lambdas={3.87,1.40,0.311,0.115,0.0317,0.0127},
  alphas={0.026048,0.128237,0.406905,0.188039,0.212700,0.038070},
  Beta=0.006488);
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>The values of <code>alphas</code> are those of the table and add up to 0.999999, so <code>sum(betas)</code> is smaller than <code>Beta</code> by one part in a million.</p>
</html>"));
end precursorGroups_6_TRACEdefault;
