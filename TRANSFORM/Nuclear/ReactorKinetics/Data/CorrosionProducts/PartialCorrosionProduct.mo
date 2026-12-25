within TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts;
partial record PartialCorrosionProduct "Base class for corrosion product records"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("",0) "Names of groups";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of groups";
  constant Real C_nominal[nC]=fill(1e14, nC) "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  // Data
  parameter SItf.InverseTime[nC] lambdas = fill(0,nC) "Decay constants for each group";
  constant Real[nC,nC] parents = fill(0,nC,nC) "# of atoms of the row substance per decay of the column one";
  parameter SI.Energy w_near_decay[nC]=fill(0, nC)
    "Near-field energy released per decay (e.g., beta)";
  parameter SI.Energy w_far_decay[nC]=fill(0, nC)
    "Far-field energy released per decay (e.g., gamma)";
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the data of corrosion products carried by the coolant: names, decay constants, the energy released per decay near the place of decay (beta) and farther away (gamma), and which substance decays into which (<code>parents</code>).</p>
<p>By default the substances do not decay and release no energy. To use other substances, extend this record. <code>C_nominal</code> is described in <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data\">Data</a>.</p>
</html>"));
end PartialCorrosionProduct;
