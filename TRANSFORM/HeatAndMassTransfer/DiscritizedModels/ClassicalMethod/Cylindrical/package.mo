within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.ClassicalMethod;
package Cylindrical "Finite difference methods for cylinders"
  extends Modelica.Icons.BasesPackage;

annotation (Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
          {100,100}})),    Documentation(info="<html>
<p>Methods to select in <code>Cylinder_FD</code>.</p>
<h4>Choosing</h4>
<ul>
<li><code>NodeCentered</code> methods: for temperatures at the bottom and top faces.</li>
<li><code>AxVolCentered</code> methods: for a connection to the heat ports of a pipe.</li>
</ul>
<p>A new method extends <code>BaseClasses.Partial_FDCond_Cylinder</code>.</p>
</html>"));
end Cylindrical;
