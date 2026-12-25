within TRANSFORM.Obsolete.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems_old;
model Problem_6 "Single Species Drift w/ Temperature-dependent Deposition"
  extends TRANSFORM.Icons.Example;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems",
  Documentation(info="<html>
<p>Obsolete: an empty model, planned for deposition that depends on the temperature. It is kept so that older models still work and will be removed in 1.5.0. The package <code>TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems</code> holds the problems that were built.</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=20,
      __Dymola_NumberOfIntervals=400,
      __Dymola_Algorithm="Dassl"));
end Problem_6;
