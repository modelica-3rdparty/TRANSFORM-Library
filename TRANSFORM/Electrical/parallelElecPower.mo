within TRANSFORM.Electrical;
model parallelElecPower
  "Link between one power flow and one of nParallel equal flows"
  parameter Real nParallel = 1 "# of parallel components, -singleFlow.W/parallelFlow.W";
  TRANSFORM.Electrical.Interfaces.ElectricalPowerPort_Flow singleFlow "Port with the total power"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}}),
        iconTransformation(extent={{-110,-10},{-90,10}})));
  TRANSFORM.Electrical.Interfaces.ElectricalPowerPort_Flow parallelFlow "Port with the power of one of the parallel components"
    annotation (Placement(transformation(extent={{90,-10},{110,10}}),
        iconTransformation(extent={{90,-10},{110,10}})));
equation
  // mass balance
  0 =singleFlow.W + parallelFlow.W*nParallel;
  // frequency equation
  singleFlow.f =parallelFlow.f;
  annotation (defaultComponentName="nFlow",
        Icon(coordinateSystem(preserveAspectRatio=false), graphics={Bitmap(
            extent={{-100,-100},{100,100}}, fileName=
              "modelica://TRANSFORM/Resources/Images/Icons/nParallel_ElecPower.jpg"),
        Text(
          extent={{-145,-68},{155,-108}},
          textColor={0,0,0},
          textString="%name")}),                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Place one between a system and one of several equal components in parallel: <code>singleFlow</code> takes the total power and <code>parallelFlow</code> the power of one component.</p>
</html>"));
end parallelElecPower;
