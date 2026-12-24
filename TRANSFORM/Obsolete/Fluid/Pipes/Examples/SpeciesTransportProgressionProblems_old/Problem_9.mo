within TRANSFORM.Obsolete.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems_old;
model Problem_9
  "Iodine Decay to Xenon with Bubble Transport and Growth"
  extends TRANSFORM.Icons.Example;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_7",
  Documentation(info="<html>
<p>Obsolete: an empty model, planned for iodine that decays to xenon in bubbles. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_7</code> for substances that decay into one another.</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=20,
      __Dymola_NumberOfIntervals=400,
      __Dymola_Algorithm="Dassl"));
end Problem_9;
