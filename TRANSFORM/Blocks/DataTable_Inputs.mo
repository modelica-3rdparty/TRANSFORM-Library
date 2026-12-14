within TRANSFORM.Blocks;
block DataTable_Inputs
  "Table of real values that may change during a run"
  extends Modelica.Blocks.Icons.Block;
  input Real table[:, :]=fill(
        0,
        0,
        2) "Table values" annotation(Dialog(group="Inputs"));
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={               Text(
            extent={{-20,53},{19,38}},
            textColor={0,0,0},
          textString="y[2]"),                Text(
            extent={{-70,53},{-31,38}},
            textColor={0,0,0},
          textString="y[1]"),
        Line(points={{-75,60},{-75,-60},{-25,-60},{-25,60},{-75,60}}, color={0,0,
              0}),
        Line(points={{-25,30},{-75,30}}, color={0,0,0}),
        Line(points={{-75,0},{-25,0}}, color={0,0,0}),
        Line(points={{-75,-30},{-25,-30}}, color={0,0,0}),
        Line(points={{-25,60},{-25,-60},{25,-60},{25,60},{-25,60}}, color={0,0,0}),
        Line(points={{25,30},{-25,30}}, color={0,0,0}),
        Line(points={{-25,0},{25,0}}, color={0,0,0}),
        Line(points={{-25,-30},{25,-30}}, color={0,0,0}),
                                             Text(
            extent={{30,53},{69,38}},
            textColor={0,0,0},
          textString="...y[n]"),
        Line(points={{25,60},{25,-60},{75,-60},{75,60},{25,60}}, color={0,0,0}),
        Line(points={{75,30},{25,30}}, color={0,0,0}),
        Line(points={{25,0},{75,0}}, color={0,0,0}),
        Line(points={{25,-30},{75,-30}}, color={0,0,0})}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{
            100,100}})),
    Documentation(info="<html>
<p>The same as <a href=\"modelica://TRANSFORM.Blocks.DataTable\">DataTable</a>, but the values may change during a run.</p>
</html>"));
end DataTable_Inputs;
