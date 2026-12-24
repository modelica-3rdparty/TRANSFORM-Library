within TRANSFORM.Obsolete.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems_old;
model Problem_13 "Uranium Isotopes Drift w/ Transitions"
  extends TRANSFORM.Icons.Example;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_10",
  Documentation(info="<html>
<p>Obsolete: an empty model, planned for transitions between uranium isotopes in a flow. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Pipes.Examples.SpeciesTransportProgressionProblems.Problem_10</code> for the decay of uranium isotopes.</p>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=20,
      __Dymola_NumberOfIntervals=400,
      __Dymola_Algorithm="Dassl"));
end Problem_13;
