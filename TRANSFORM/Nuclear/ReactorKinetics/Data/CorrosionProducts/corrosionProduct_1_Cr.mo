within TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts;
record corrosionProduct_1_Cr "Chromium"
  extends PartialCorrosionProduct(
  extraPropertiesNames={"Chromium"},
  C_nominal=fill(1e-6, nC));
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Dissolved chromium as one stable substance: it is carried by the coolant and does not decay. The record has no data on how fast chromium dissolves or deposits; a mass transfer model supplies that.</p>
</html>"));
end corrosionProduct_1_Cr;
