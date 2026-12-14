within TRANSFORM.Fluid.Interfaces.Records;
record Medium_fluid "Medium choice of a fluid component"
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium in the component" annotation (choicesAllMatching=true);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Medium_fluid;
