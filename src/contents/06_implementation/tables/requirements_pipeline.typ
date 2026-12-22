#import "/src/common/util.typ": ref_requirement
#table(
  columns: 3,
  align: (center + horizon, start + horizon, start + horizon),
  table.header[*ID*][*Requirement*][*Rationale*],
  [#ref_requirement("req:run_checkpoint")], [Save and transfer models], [@S2R],
  [#ref_requirement("req:run_comparability")], [Stable conditions (algo+spaces)], [Comparable outcomes],
  [#ref_requirement("req:run_parameterize")], [Parameterization], [@DR],
  [#ref_requirement("req:run_data")], [Collect data], [Answer RQ],
)
