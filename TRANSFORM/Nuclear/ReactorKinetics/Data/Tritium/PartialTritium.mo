within TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium;
partial record PartialTritium "Base class for records of substances that form tritium"
  extends TRANSFORM.Icons.Record;
  constant String[:] extraPropertiesNames= fill("", 0) "Names of the tritium contributors";
  final constant Integer nC=size(extraPropertiesNames, 1) "# of tritium contributors (e.g., Li7/Li6)";
  constant Real C_nominal[nC] = fill(1e14,nC) "Nominal values of the concentrations; see the documentation of ReactorKinetics.Data";
  // Data
  parameter SItf.InverseTime[nC] lambdas "Decay constants for each tritium contributor";
  parameter SI.Area sigmasA[nC]=fill(0, nC)
    "Absorption cross-section, without tritium generation";
  parameter SI.Area sigmasT[nC]=fill(0, nC)
    "Cross-section for tritium generation";
  constant Real[nC,nC] parents = fill(0,nC,nC) "# of atoms of the row substance per decay of the column one";
  parameter SI.Energy w_near_decay[nC]=fill(0, nC)
    "Near-field energy released per decay (e.g., beta)";
  parameter SI.Energy w_far_decay[nC]=fill(0, nC)
    "Far-field energy released per decay (e.g., gamma)";
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base class for the substances in a coolant from which neutrons make tritium: names, decay constants, and two cross-sections of each, <code>sigmasT</code> for reactions that make tritium and <code>sigmasA</code> for all other absorption. The loss of a substance follows from their sum.</p>
<p><code>parents</code> and the energies per decay have the same meaning as in <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct\">PartialFissionProduct</a>; <code>C_nominal</code> is described in <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Data\">Data</a>.</p>
</html>"));
end PartialTritium;
