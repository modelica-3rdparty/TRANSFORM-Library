within TRANSFORM.Blocks;
block IntegerTable "Table of integer parameters for use by other components"
  extends Modelica.Blocks.Icons.IntegerBlock;
  parameter Integer table[:, :]=fill(
        0,
        0,
        2) "Table values";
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
<p>Table of integers entered in the parameter window, for example indices or numbers of components, for other components to read as <code>data.table</code> when the block is named <code>data</code>. The values are parameters and do not change during a run. <a href=\"modelica://TRANSFORM.Blocks.DataTable\">DataTable</a> is the same for real numbers.</p>
</html>"));
end IntegerTable;
