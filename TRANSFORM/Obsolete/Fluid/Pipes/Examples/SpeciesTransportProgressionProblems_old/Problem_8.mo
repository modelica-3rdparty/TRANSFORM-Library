within TRANSFORM.Obsolete.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems_old;
model Problem_8 "I-135 Decay to Xe-135 with Non-uniform concentrations"
  extends TRANSFORM.Icons.Example;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_7",
  Documentation(info="<html>
<p>Obsolete: an empty model, planned for the decay of I-135 to Xe-135. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_7</code> for substances that decay into one another.</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=20,
      __Dymola_NumberOfIntervals=400,
      __Dymola_Algorithm="Dassl"));
end Problem_8;
