#import "/src/deps.typ": lilaq as lq, regoli

#let data = regoli.npz(path("/vendor/data/sysid_signals.npz"))
#let channels = ("ax", "ay", "rx", "ry", "rz")

#show: lq.layout


#grid(
    columns: 2,
    align: horizon,
    row-gutter: 4pt,
    column-gutter: 8pt,
    ..channels
        .enumerate()
        .map(((i, name)) => {
        let vals = data.at(name)
        let mesh = lq.colormesh(
            range(vals.len()),
            (0, 1),
            (vals,),
        )
        let is_last = i == channels.len() - 1
        (
            lq.diagram(
            height: 1cm,
            xaxis: if is_last { (label: [t]) } else { (ticks: none, label: none) },
            yaxis: (ticks: none, label: name),
            mesh,
            ),
            lq.colorbar(
            mesh,
            height: 1cm,
            yaxis: (position: right, lim: (calc.min(..vals), calc.max(..vals)), ticks: (calc.min(..vals), calc.max(..vals))),
            ),
        )
        })
        .flatten(),
)
