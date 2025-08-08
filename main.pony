use "collections"
use "time"
use "random"

use @sleep[I32](seconds: U32)

actor GossipActor
  let _env: Env
  let _id: USize
  var _heard_count: USize = 0
  let _neighbors: Array[GossipActor] = Array[GossipActor]
  let _max_heard: USize = 10
  let _rand: Rand

  new create(env: Env, id: USize, seed: U64) =>
    _env = env
    _id = id
    _rand = Rand(seed)

  be add_neighbor(neighbor: GossipActor) =>
    _neighbors.push(neighbor)

  be receive_rumor() =>
    _heard_count = _heard_count + 1
    if _heard_count <= _max_heard then
      try
        let target = _neighbors(_rand.ulong().usize() % _neighbors.size())?
        target.receive_rumor()
      end
    elseif _heard_count == (_max_heard + 1) then
      _env.out.print("Actor " + _id.string() + " done")
    end

actor PushSumActor
  let _env: Env
  let _id: USize
  var _s: F64
  var _w: F64 = 1.0
  var _unchanged_count: USize = 0
  let _neighbors: Array[PushSumActor] = Array[PushSumActor]
  let _epsilon: F64 = 1e-10
  let _max_unchanged: USize = 3
  let _rand: Rand

  new create(env: Env, id: USize, seed: U64) =>
    _env = env
    _id = id
    _s = id.f64()
    _rand = Rand(seed)

  be add_neighbor(neighbor: PushSumActor) =>
    _neighbors.push(neighbor)

  be receive(s: F64, w: F64) =>
    let old_ratio = _s / _w
    _s = _s + s
    _w = _w + w
    let new_ratio = _s / _w

    if (old_ratio - new_ratio).abs() < _epsilon then
      _unchanged_count = _unchanged_count + 1
    else
      _unchanged_count = 0
    end

    if _unchanged_count < _max_unchanged then
      try
        let target = _neighbors(_rand.ulong().usize() % _neighbors.size())?
        _s = _s / 2
        _w = _w / 2
        target.receive(_s, _w)
      end
    elseif _unchanged_count == _max_unchanged then
      _env.out.print("Actor " + _id.string() + " converged with s/w = " + (_s/_w).string())
    end

actor Main
  let _rand: Rand

  new create(env: Env) =>
    _rand = Rand(Time.nanos())
    try
      let args = env.args
      if args.size() < 4 then
        env.out.print("Usage: project2 numNodes topology algorithm")
        return
      end

      let node_count = args(1)?.usize()?
      let topology = args(2)?
      let algorithm = args(3)?

      let start_time = Time.nanos()

      match algorithm
      | "gossip" => run_gossip(env, node_count, topology)
      | "push-sum" => run_push_sum(env, node_count, topology)
      else
        env.out.print("Invalid algorithm. Use 'gossip' or 'push-sum'.")
        return
      end

      // Wait for convergence (this is a simplification)
      env.out.print("Waiting for convergence...")
      @sleep(5)

      let end_time = Time.nanos()
      env.out.print("Time taken: " + ((end_time - start_time).f64() / 1e9).string() + " seconds")
    else
      env.out.print("Error processing arguments")
    end

  fun ref run_gossip(env: Env, node_count: USize, topology: String) =>
    let actors = Array[GossipActor]
    for i in Range(0, node_count) do
      actors.push(GossipActor(env, i, _rand.next()))
    end
    build_topology_gossip(env, actors, topology)
    try actors(0)?.receive_rumor() end

  fun ref run_push_sum(env: Env, node_count: USize, topology: String) =>
    let actors = Array[PushSumActor]
    for i in Range(0, node_count) do
      actors.push(PushSumActor(env, i, _rand.next()))
    end
    build_topology_push_sum(env, actors, topology)
    try actors(0)?.receive(0, 0) end

  fun ref build_topology_gossip(env: Env, actors: Array[GossipActor], topology: String) =>
    match topology
    | "full" =>
      for i in Range(0, actors.size()) do
        for j in Range(0, actors.size()) do
          if i != j then
            try actors(i)?.add_neighbor(actors(j)?) end
          end
        end
      end
    | "3D" =>
      let side = (actors.size().f64().pow(1.0/3.0).ceil()).usize()
      for x in Range(0, side) do
        for y in Range(0, side) do
          for z in Range(0, side) do
            let idx = ((x * side * side) + (y * side) + z)
            if idx < actors.size() then
              if x > 0 then try actors(idx)?.add_neighbor(actors(((x-1) * (side * side)) + (y * side) + z)?) end end
              if x < (side-1) then try actors(idx)?.add_neighbor(actors(((x+1) * (side * side)) + (y * side) + z)?) end end
              if y > 0 then try actors(idx)?.add_neighbor(actors((x * (side * side)) + ((y-1) * side) + z)?) end end
              if y < (side-1) then try actors(idx)?.add_neighbor(actors((x * (side * side)) + ((y+1) * side) + z)?) end end
              if z > 0 then try actors(idx)?.add_neighbor(actors((x * (side * side)) + (y * side) + (z-1))?) end end
              if z < (side-1) then try actors(idx)?.add_neighbor(actors((x * (side * side)) + (y * side) + (z+1))?) end end
            end
          end
        end
      end
    | "line" =>
      for i in Range(1, actors.size()) do
        try
          actors(i)?.add_neighbor(actors(i-1)?)
          actors(i-1)?.add_neighbor(actors(i)?)
        end
      end
    | "imp3D" =>
      build_topology_gossip(env, actors, "3D")
      for i in Range(0, actors.size()) do
        let random_neighbor = _rand.ulong().usize() % actors.size()
        if i != random_neighbor then
          try actors(i)?.add_neighbor(actors(random_neighbor)?) end
        end
      end
    else
      env.out.print("Invalid topology. Use 'full', '3D', 'line', or 'imp3D'.")
    end

  fun ref build_topology_push_sum(env: Env, actors: Array[PushSumActor], topology: String) =>
    match topology
    | "full" =>
      for i in Range(0, actors.size()) do
        for j in Range(0, actors.size()) do
          if i != j then
            try actors(i)?.add_neighbor(actors(j)?) end
          end
        end
      end
    | "3D" =>
      let side = (actors.size().f64().pow(1.0/3.0).ceil()).usize()
      for x in Range(0, side) do
        for y in Range(0, side) do
          for z in Range(0, side) do
            let idx = ((x * side * side) + (y * side) + z)
            if idx < actors.size() then
              if x > 0 then try actors(idx)?.add_neighbor(actors(((x-1) * (side * side)) + (y * side) + z)?) end end
              if x < (side-1) then try actors(idx)?.add_neighbor(actors(((x+1) * (side * side)) + (y * side) + z)?) end end
              if y > 0 then try actors(idx)?.add_neighbor(actors((x * (side * side)) + ((y-1) * side) + z)?) end end
              if y < (side-1) then try actors(idx)?.add_neighbor(actors((x * (side * side)) + ((y+1) * side) + z)?) end end
              if z > 0 then try actors(idx)?.add_neighbor(actors((x * (side * side)) + (y * side) + (z-1))?) end end
              if z < (side-1) then try actors(idx)?.add_neighbor(actors((x * (side * side)) + (y * side) + (z+1))?) end end
            end
          end
        end
      end
    | "line" =>
      for i in Range(1, actors.size()) do
        try
          actors(i)?.add_neighbor(actors(i-1)?)
          actors(i-1)?.add_neighbor(actors(i)?)
        end
      end
    | "imp3D" =>
      build_topology_push_sum(env, actors, "3D")
      for i in Range(0, actors.size()) do
        let random_neighbor = _rand.ulong().usize() % actors.size()
        if i != random_neighbor then
          try actors(i)?.add_neighbor(actors(random_neighbor)?) end
        end
      end
    else
      env.out.print("Invalid topology. Use 'full', '3D', 'line', or 'imp3D'.")
    end