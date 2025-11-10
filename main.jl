using Graphs
using SimpleWeightedGraphs
using Printf
using Statistics

const REPORT_ROOT = "reports"

# Atalho para ler diretamente a matriz de pesos compartilhada, evitando reconstruir arestas ao consultar custos entre funções dos módulos auxiliares.
@inline function weight_of(layout::SimpleWeightedGraph, source::Int, target::Int)::Float64
    return weights(layout)[source, target]
end

if !isdefined(@__MODULE__, :StoreData)
    @eval module StoreData
        using ..Graphs
        using ..SimpleWeightedGraphs

        # Distâncias em metros entre pares de lojas, mapeadas a partir do mapa do shopping em 2025-10. Essa planilha é a fonte-oficial para o algoritmo.
        const STORE_EDGES::Vector{Tuple{String,String,Float64}} = [
            ("Adidas", "American Sport", 380.0)
            ("Adidas", "Asics", 54.0)
            ("Adidas", "Bluebeach", 227.0)
            ("Adidas", "Columbia", 283.0)
            ("Adidas", "Fila", 69.0)
            ("Adidas", "Lacoste", 152.0)
            ("Adidas", "Live!", 243.0)
            ("Adidas", "LupoA", 38.0)
            ("Adidas", "LupoB", 272.0)
            ("Adidas", "Mizuno", 290.0)
            ("Adidas", "Mormaii", 121.0)
            ("Adidas", "Nba Store", 314.0)
            ("Adidas", "New Balance", 296.0)
            ("Adidas", "Nike Factory Store", 142.0)
            ("Adidas", "Oakley", 222.0)
            ("Adidas", "Puma", 275.0)
            ("Adidas", "Reebok", 180.0)
            ("Adidas", "The North Face", 232.0)
            ("Adidas", "Track&Field", 117.0)
            ("Adidas", "Under Armour", 156.0)
            ("American Sport", "Asics", 347.0)
            ("American Sport", "Bluebeach", 587.0)
            ("American Sport", "Columbia", 129.0)
            ("American Sport", "Fila", 340.0)
            ("American Sport", "Lacoste", 512.0)
            ("American Sport", "Live!", 514.0)
            ("American Sport", "LupoA", 354.0)
            ("American Sport", "LupoB", 137.0)
            ("American Sport", "Mizuno", 561.0)
            ("American Sport", "Mormaii", 354.0)
            ("American Sport", "Nba Store", 114.0)
            ("American Sport", "New Balance", 567.0)
            ("American Sport", "Nike Factory Store", 502.0)
            ("American Sport", "Oakley", 175.0)
            ("American Sport", "Puma", 634.0)
            ("American Sport", "Reebok", 231.0)
            ("American Sport", "The North Face", 178.0)
            ("American Sport", "Track&Field", 476.0)
            ("American Sport", "Under Armour", 398.0)
            ("Asics", "Bluebeach", 261.0)
            ("Asics", "Columbia", 251.0)
            ("Asics", "Fila", 36.0)
            ("Asics", "Lacoste", 186.0)
            ("Asics", "Live!", 253.0)
            ("Asics", "LupoA", 29.0)
            ("Asics", "LupoB", 239.0)
            ("Asics", "Mizuno", 300.0)
            ("Asics", "Mormaii", 98.0)
            ("Asics", "Nba Store", 281.0)
            ("Asics", "New Balance", 306.0)
            ("Asics", "Nike Factory Store", 176.0)
            ("Asics", "Oakley", 190.0)
            ("Asics", "Puma", 308.0)
            ("Asics", "Reebok", 148.0)
            ("Asics", "The North Face", 200.0)
            ("Asics", "Track&Field", 150.0)
            ("Asics", "Under Armour", 133.0)
            ("Bluebeach", "Columbia", 490.0)
            ("Bluebeach", "Fila", 276.0)
            ("Bluebeach", "Lacoste", 99.0)
            ("Bluebeach", "Live!", 147.0)
            ("Bluebeach", "LupoA", 245.0)
            ("Bluebeach", "LupoB", 479.0)
            ("Bluebeach", "Mizuno", 194.0)
            ("Bluebeach", "Mormaii", 256.0)
            ("Bluebeach", "Nba Store", 515.0)
            ("Bluebeach", "New Balance", 199.0)
            ("Bluebeach", "Nike Factory Store", 90.0)
            ("Bluebeach", "Oakley", 429.0)
            ("Bluebeach", "Puma", 66.0)
            ("Bluebeach", "Reebok", 381.0)
            ("Bluebeach", "The North Face", 439.0)
            ("Bluebeach", "Track&Field", 119.0)
            ("Bluebeach", "Under Armour", 219.0)
            ("Columbia", "Fila", 243.0)
            ("Columbia", "Lacoste", 416.0)
            ("Columbia", "Live!", 419.0)
            ("Columbia", "LupoA", 258.0)
            ("Columbia", "LupoB", 14.0)
            ("Columbia", "Mizuno", 466.0)
            ("Columbia", "Mormaii", 258.0)
            ("Columbia", "Nba Store", 91.0)
            ("Columbia", "New Balance", 471.0)
            ("Columbia", "Nike Factory Store", 406.0)
            ("Columbia", "Oakley", 122.0)
            ("Columbia", "Puma", 538.0)
            ("Columbia", "Reebok", 136.0)
            ("Columbia", "The North Face", 56.0)
            ("Columbia", "Track&Field", 380.0)
            ("Columbia", "Under Armour", 302.0)
            ("Fila", "Lacoste", 201.0)
            ("Fila", "Live!", 264.0)
            ("Fila", "LupoA", 43.0)
            ("Fila", "LupoB", 232.0)
            ("Fila", "Mizuno", 311.0)
            ("Fila", "Mormaii", 109.0)
            ("Fila", "Nba Store", 280.0)
            ("Fila", "New Balance", 317.0)
            ("Fila", "Nike Factory Store", 191.0)
            ("Fila", "Oakley", 182.0)
            ("Fila", "Puma", 323.0)
            ("Fila", "Reebok", 149.0)
            ("Fila", "The North Face", 192.0)
            ("Fila", "Track&Field", 165.0)
            ("Fila", "Under Armour", 144.0)
            ("Lacoste", "Live!", 115.0)
            ("Lacoste", "LupoA", 170.0)
            ("Lacoste", "LupoB", 404.0)
            ("Lacoste", "Mizuno", 162.0)
            ("Lacoste", "Mormaii", 182.0)
            ("Lacoste", "Nba Store", 440.0)
            ("Lacoste", "New Balance", 168.0)
            ("Lacoste", "Nike Factory Store", 34.0)
            ("Lacoste", "Oakley", 354.0)
            ("Lacoste", "Puma", 146.0)
            ("Lacoste", "Reebok", 307.0)
            ("Lacoste", "The North Face", 365.0)
            ("Lacoste", "Track&Field", 44.0)
            ("Lacoste", "Under Armour", 144.0)
            ("Live!", "LupoA", 250.0)
            ("Live!", "LupoB", 407.0)
            ("Live!", "Mizuno", 56.0)
            ("Live!", "Mormaii", 164.0)
            ("Live!", "Nba Store", 422.0)
            ("Live!", "New Balance", 62.0)
            ("Live!", "Nike Factory Store", 106.0)
            ("Live!", "Oakley", 358.0)
            ("Live!", "Puma", 194.0)
            ("Live!", "Reebok", 289.0)
            ("Live!", "The North Face", 368.0)
            ("Live!", "Track&Field", 134.0)
            ("Live!", "Under Armour", 127.0)
            ("LupoA", "LupoB", 247.0)
            ("LupoA", "Mizuno", 297.0)
            ("LupoA", "Mormaii", 96.0)
            ("LupoA", "Nba Store", 288.0)
            ("LupoA", "New Balance", 303.0)
            ("LupoA", "Nike Factory Store", 160.0)
            ("LupoA", "Oakley", 197.0)
            ("LupoA", "Puma", 292.0)
            ("LupoA", "Reebok", 155.0)
            ("LupoA", "The North Face", 207.0)
            ("LupoA", "Track&Field", 134.0)
            ("LupoA", "Under Armour", 130.0)
            ("LupoB", "Mizuno", 455.0)
            ("LupoB", "Mormaii", 247.0)
            ("LupoB", "Nba Store", 99.0)
            ("LupoB", "New Balance", 460.0)
            ("LupoB", "Nike Factory Store", 394.0)
            ("LupoB", "Oakley", 112.0)
            ("LupoB", "Puma", 527.0)
            ("LupoB", "Reebok", 124.0)
            ("LupoB", "The North Face", 45.0)
            ("LupoB", "Track&Field", 369.0)
            ("LupoB", "Under Armour", 291.0)
            ("Mizuno", "Mormaii", 211.0)
            ("Mizuno", "Nba Store", 469.0)
            ("Mizuno", "New Balance", 16.0)
            ("Mizuno", "Nike Factory Store", 153.0)
            ("Mizuno", "Oakley", 405.0)
            ("Mizuno", "Puma", 208.0)
            ("Mizuno", "Reebok", 336.0)
            ("Mizuno", "The North Face", 415.0)
            ("Mizuno", "Track&Field", 182.0)
            ("Mizuno", "Under Armour", 174.0)
            ("Mormaii", "Nba Store", 260.0)
            ("Mormaii", "New Balance", 217.0)
            ("Mormaii", "Nike Factory Store", 169.0)
            ("Mormaii", "Oakley", 195.0)
            ("Mormaii", "Puma", 302.0)
            ("Mormaii", "Reebok", 127.0)
            ("Mormaii", "The North Face", 205.0)
            ("Mormaii", "Track&Field", 159.0)
            ("Mormaii", "Under Armour", 46.0)
            ("Nba Store", "New Balance", 475.0)
            ("Nba Store", "Nike Factory Store", 430.0)
            ("Nba Store", "Oakley", 170.0)
            ("Nba Store", "Puma", 562.0)
            ("Nba Store", "Reebok", 139.0)
            ("Nba Store", "The North Face", 131.0)
            ("Nba Store", "Track&Field", 410.0)
            ("Nba Store", "Under Armour", 306.0)
            ("New Balance", "Nike Factory Store", 159.0)
            ("New Balance", "Oakley", 410.0)
            ("New Balance", "Puma", 210.0)
            ("New Balance", "Reebok", 342.0)
            ("New Balance", "The North Face", 420.0)
            ("New Balance", "Track&Field", 187.0)
            ("New Balance", "Under Armour", 179.0)
            ("Nike Factory Store", "Oakley", 350.0)
            ("Nike Factory Store", "Puma", 137.0)
            ("Nike Factory Store", "Reebok", 302.0)
            ("Nike Factory Store", "The North Face", 360.0)
            ("Nike Factory Store", "Track&Field", 39.0)
            ("Nike Factory Store", "Under Armour", 139.0)
            ("Oakley", "Puma", 477.0)
            ("Oakley", "Reebok", 95.0)
            ("Oakley", "The North Face", 72.0)
            ("Oakley", "Track&Field", 319.0)
            ("Oakley", "Under Armour", 241.0)
            ("Puma", "Reebok", 429.0)
            ("Puma", "The North Face", 487.0)
            ("Puma", "Track&Field", 166.0)
            ("Puma", "Under Armour", 266.0)
            ("Reebok", "The North Face", 84.0)
            ("Reebok", "Track&Field", 277.0)
            ("Reebok", "Under Armour", 173.0)
            ("The North Face", "Track&Field", 329.0)
            ("The North Face", "Under Armour", 251.0)
            ("Track&Field", "Under Armour", 124.0)
        ]

        # Lista as lojas ordenadas alfabeticamente a partir do conjunto de arestas. É feita uma ordenacao deterministica para garantir reprodução dos índices.
        function store_names(edges::Vector{Tuple{String,String,Float64}})::Vector{String}
            names = String[]
            sizehint!(names, length(edges) * 2)
            for (origin, target, _) in edges
                push!(names, origin)
                push!(names, target)
            end
            return sort(unique(names))
        end

        # Cria mapeamento nome -> id. Prefiro construir explicitamente para poder comentar eventuais conflitos (nomes duplicados seriam barrados a seguir).
        function name_index_map(names::Vector{String})::Dict{String,Int}
            mapping = Dict{String,Int}()
            for (idx, name) in enumerate(names)
                haskey(mapping, name) && error("Nome de loja duplicado detectado: $name.")
                mapping[name] = idx
            end
            return mapping
        end

        # Reordena os extremos alfabeticamente para servir como chave no sort.
        @inline function canonical_edge_key(u::String, v::String)::Tuple{String,String}
            return u <= v ? (u, v) : (v, u)
        end

        #Organiza as arestas por peso e, em caso de empate, pelo par ordenado de nomes. Essa ordenação esta alinhada com a mensagem exibida em `build_graph_and_mst`.
        function sort_edges_for_mst(edges::Vector{Tuple{String,String,Float64}})
            return sort(edges; by = edge -> begin
                weight = edge[3]
                key_u, key_v = canonical_edge_key(edge[1], edge[2])
                return (weight, key_u, key_v)
            end)
        end

        # Gera o grafo completo com as distancias fornecidas, executa Kruskal e retorna a MST como grafo ponderado. Também faz a impressão da regra de ordenação para diagnóstico rápido em execuções interativas.
        function build_graph_and_mst(edges::Vector{Tuple{String,String,Float64}})
            names = store_names(edges)
            name_to_id = name_index_map(names)
            node_count = length(names)

            sorted_edges = sort_edges_for_mst(edges)
            g_complete = SimpleWeightedGraph(node_count)
            for (u_name, v_name, weight) in sorted_edges
                weight <= 0.0 && error("Peso não positivo registrado para $u_name <-> $v_name: $weight.")
                add_edge!(g_complete, name_to_id[u_name], name_to_id[v_name], weight)
            end
            println("Kruskal: ordenação estável aplicada sobre (peso, nome_u, nome_v).")

            parent = collect(1:node_count)
            rank = fill(0, node_count)

            function find_root(vertex::Int)::Int
                while parent[vertex] != vertex
                    parent[vertex] = parent[parent[vertex]]
                    vertex = parent[vertex]
                end
                return vertex
            end

            function union_sets!(a::Int, b::Int)::Bool
                root_a = find_root(a)
                root_b = find_root(b)
                root_a == root_b && return false
                if rank[root_a] < rank[root_b]
                    parent[root_a] = root_b
                elseif rank[root_a] > rank[root_b]
                    parent[root_b] = root_a
                else
                    parent[root_b] = root_a
                    rank[root_a] += 1
                end
                return true
            end
            mst_edges = Tuple{Int,Int,Float64}[]
            for (u_name, v_name, weight) in sorted_edges
                u = name_to_id[u_name]
                v = name_to_id[v_name]
                if union_sets!(u, v)
                    push!(mst_edges, (u, v, weight))
                    length(mst_edges) == node_count - 1 && break
                end
            end

            length(mst_edges) == node_count - 1 ||
                error("Não foi possivel construir MST: grafo desconexo ou pesos inconsistentes.")

            mst_graph = SimpleWeightedGraph(node_count)
            for (u, v, weight) in mst_edges
                add_edge!(mst_graph, u, v, weight)
            end

            return g_complete, mst_graph, names
        end

        export STORE_EDGES,
               store_names,
               name_index_map,
               sort_edges_for_mst,
               build_graph_and_mst
    end
end

using .StoreData: STORE_EDGES, build_graph_and_mst

if !isdefined(@__MODULE__, :LCAUtils)
    @eval module LCAUtils
        using ..Graphs
        using ..SimpleWeightedGraphs
        import ..weight_of

        struct LCAIndex
            root::Int
            n::Int
            LOG::Int
            depth::Vector{Int}
            dist::Vector{Float64}
            up::Matrix{Int}
        end

        # Constrói estrutura de lifting binário usando DFS iterativo a partir da âncora.
        function build_lca(g::SimpleWeightedGraph, root::Int)::LCAIndex
            n = nv(g)
            n > 0 || error("Grafo vazio nao suportado.")
            root in 1:n || error("Raiz $root fora do intervalo 1..$n.")

            LOG = ceil(Int, log2(n)) + 1
            depth = fill(-1, n)
            dist = zeros(Float64, n)
            up = fill(0, LOG, n)
            visited = falses(n)

            stack = Vector{Tuple{Int,Int}}()
            push!(stack, (root, 0))
            depth[root] = 0
            dist[root] = 0.0
            visited[root] = true

            while !isempty(stack)
                node, parent = pop!(stack)
                up[1, node] = parent
                for neighbor in neighbors(g, node)
                    visited[neighbor] && continue
                    visited[neighbor] = true
                    depth[neighbor] = depth[node] + 1
                    dist[neighbor] = dist[node] + weight_of(g, node, neighbor)
                    push!(stack, (neighbor, node))
                end
            end

            for lvl in 2:LOG
                for v in 1:n
                    ancestor = up[lvl - 1, v]
                    up[lvl, v] = ancestor > 0 ? up[lvl - 1, ancestor] : 0
                end
            end

            return LCAIndex(root, n, LOG, depth, dist, up)
        end

        # Calcula o ancestral comum mais baixo (LCA) de u e v em O(1) amortizado.
        function lca(idx::LCAIndex, u::Int, v::Int)::Int
            1 <= u <= idx.n || error("Vértice u=$u fora do intervalo.")
            1 <= v <= idx.n || error("Vértice v=$v fora do intervalo.")
            depth_u = idx.depth[u]
            depth_v = idx.depth[v]
            depth_u >= 0 || error("Vértice u=$u não alcancado a partir da raiz $(idx.root).")
            depth_v >= 0 || error("Vértice v=$v não alcancado a partir da raiz $(idx.root).")

            if depth_u < depth_v
                u, v = v, u
                depth_u, depth_v = depth_v, depth_u
            end

            diff = depth_u - depth_v
            for lvl in idx.LOG:-1:1
                step = 1 << (lvl - 1)
                diff < step && continue
                u = idx.up[lvl, u]
                diff -= step
                u == 0 && return idx.root
            end

            u == v && return u

            for lvl in idx.LOG:-1:1
                ancestor_u = idx.up[lvl, u]
                ancestor_v = idx.up[lvl, v]
                if ancestor_u != ancestor_v
                    u = ancestor_u
                    v = ancestor_v
                end
            end

            return idx.up[1, u] == 0 ? idx.root : idx.up[1, u]
        end

        # Distância ponderada entre u e v via ancestral comum.
        function distance_between(idx::LCAIndex, u::Int, v::Int)::Float64
            ancestor = lca(idx, u, v)
            return idx.dist[u] + idx.dist[v] - 2 * idx.dist[ancestor]
        end

        export LCAIndex, build_lca, lca, distance_between
    end
end

if !isdefined(@__MODULE__, :MallAccessibility)
    @eval module MallAccessibility
        using ..Graphs
        using ..SimpleWeightedGraphs
        using ..Statistics
        using ..Printf: @sprintf
        import ..weight_of

        const ROUTE_TOLERANCE = 1.0e-9

        # Registro compacto com informações de acessibilidade de cada loja. São armazenados os ids e nomes para evitar lookups caros durante impressões recorrentes.
        struct StoreAccessibility
            node_id::Int
            node_name::String
            distance::Float64
            hop_count::Int
            path_vertices::Vector{Int}
            path_labels::Vector{String}
        end

        # Varre a MST com DFS iterativo, acumulando custo, predecessor e hops em uma única passada a partir da âncora.
        function accumulate_tree_paths(layout::SimpleWeightedGraph, anchor::Int)
            anchor in vertices(layout) || error("Âncora fora do grafo: $anchor.")
            n = nv(layout)
            distances = fill(Inf, n)
            parents = fill(0, n)
            hops = fill(-1, n)

            distances[anchor] = 0.0
            parents[anchor] = anchor
            hops[anchor] = 0

            visited = falses(n)
            stack = Int[]
            push!(stack, anchor)
            visited[anchor] = true

            while !isempty(stack)
                node = pop!(stack)
                for neighbor in neighbors(layout, node)
                    visited[neighbor] && continue
                    visited[neighbor] = true
                    distances[neighbor] = distances[node] + weight_of(layout, node, neighbor)
                    parents[neighbor] = node
                    hops[neighbor] = hops[node] + 1
                    push!(stack, neighbor)
                end
            end

            return distances, parents, hops
        end

        # Reconstrói o percurso da âncora até a loja; retorna um vetor vazio quando algum elo não foi visitado (destino inalcançável).
        function unwind_path(parents::Vector{Int}, source::Int, target::Int)::Vector{Int}
            trail = Int[]
            current = target
            while true
                push!(trail, current)
                current == source && break
                parent = parents[current]
                parent <= 0 && return Int[]
                current = parent
            end
            reverse!(trail)
            return trail
        end

        # Calcula distancias minimas na MST, reconstrói percursos e monta registros humanamente legíveis. O resultado é ordenado por nome de loja para que os relatórios conversem com o caderno de campo.
        function derive_metrics(layout::SimpleWeightedGraph,
                                store_names::Vector{String},
                                anchor::Int)
            distances, parents, hops = accumulate_tree_paths(layout, anchor)

            metrics = StoreAccessibility[]
            for store_idx in eachindex(store_names)
                distance = distances[store_idx]
                if isfinite(distance)
                    path_vertices = unwind_path(parents, anchor, store_idx)
                    isempty(path_vertices) && error("Distância finita sem caminho reconstruído para loja $(store_names[store_idx]).")
                    @assert path_vertices[1] == anchor "Caminho nao inicia na âncora."
                    hop_count = hops[store_idx]
                    path_labels = [store_names[v] for v in path_vertices]
                else
                    path_vertices = Int[]
                    path_labels = String[]
                    hop_count = 0
                end

                if store_idx == anchor
                    abs(distance) <= ROUTE_TOLERANCE || error("Âncora deveria ter distância zero; encontrei $distance.")
                    hop_count == 0 || error("Hop count da âncora deve ser zero.")
                end

                push!(metrics, StoreAccessibility(store_idx,
                                                  store_names[store_idx],
                                                  distance,
                                                  hop_count,
                                                  path_vertices,
                                                  path_labels))
            end

            sort!(metrics, by = m -> m.node_name)
            return metrics, distances, parents
        end

        # Inicializa centroides usando extremos observados. É feito esse chute simples porque reflete a amplitude real da MST sem heurísticas opacas.
        function seed_centroids(distances::Vector{Float64})::Tuple{Float64,Float64}
            sorted = sort(distances)
            return (sorted[1], sorted[end])
        end

        # Aplica K-Means (k=2) sobre as distâncias, excluindo a âncora. É feito via iteração para poder abortar quando algum cluster esvaziar, situação comum em layouts muito compactos.
        function segment_by_distance(metrics::Vector{StoreAccessibility},
                                     anchor_id::Int;
                                     max_iters::Int = 80,
                                     tol::Float64 = 1.0e-5)
            eligible_slots = [slot for (slot, metric) in enumerate(metrics)
                              if metric.node_id != anchor_id && isfinite(metric.distance)]
            length(eligible_slots) >= 2 || error("K-Means requer pelo menos duas lojas alcançáveis (sem contar a âncora).")

            distances = [metrics[slot].distance for slot in eligible_slots]
            centroids = collect(seed_centroids(distances))

            assignments_local = fill(0, length(eligible_slots))
            for iter in 1:max_iters
                changed = false

                for (pos, slot) in enumerate(eligible_slots)
                    metric = metrics[slot]
                    δ0 = abs(metric.distance - centroids[1])
                    δ1 = abs(metric.distance - centroids[2])
                    new_cluster = δ0 <= δ1 ? 1 : 2
                    if assignments_local[pos] != new_cluster
                        assignments_local[pos] = new_cluster
                        changed = true
                    end
                end

                cluster_a = [distances[idx] for idx in eachindex(distances) if assignments_local[idx] == 1]
                cluster_b = [distances[idx] for idx in eachindex(distances) if assignments_local[idx] == 2]
                isempty(cluster_a) && error("Cluster vazio para k=2 (iteração $iter).")
                isempty(cluster_b) && error("Cluster vazio para k=2 (iteração $iter).")

                new_mu_a = mean(cluster_a)
                new_mu_b = mean(cluster_b)

                if maximum(abs.([new_mu_a - centroids[1], new_mu_b - centroids[2]])) < tol && !changed
                    centroids .= (new_mu_a, new_mu_b)
                    break
                end

                centroids[1] = new_mu_a
                centroids[2] = new_mu_b
            end

            assignments = fill(0, length(metrics))
            for (pos, slot) in enumerate(eligible_slots)
                assignments[slot] = assignments_local[pos]
            end

            anchor_cluster = centroids[1] <= centroids[2] ? 1 : 2
            anchor_slot = findfirst(m -> m.node_id == anchor_id, metrics)
            anchor_slot === nothing && error("Nao encontrei a ancora entre as metricas.")
            assignments[anchor_slot] = anchor_cluster

            for slot in eachindex(metrics)
                assignments[slot] == 0 && (assignments[slot] = anchor_cluster)
            end

            return centroids, assignments
        end

        # Traduz o resultado do K-Means em uma estrutura amigável para relatórios.
        function describe_clusters(metrics::Vector{StoreAccessibility},
                                   centroids::Vector{Float64},
                                   assignments::Vector{Int},
                                   anchor_id::Int)
            ordering = centroids[1] <= centroids[2] ? (1, 2) : (2, 1)
            labels = Dict(ordering[1] => "bem posicionado", ordering[2] => "mal posicionado")

            anchor_slot = findfirst(m -> m.node_id == anchor_id, metrics)
            anchor_slot === nothing && error("Âncora inexistente nas métricas.")

            clusters = Dict{Symbol,Any}[]
            for cluster_id in ordering
                members = [metrics[idx] for idx in eachindex(metrics)
                           if assignments[idx] == cluster_id && idx != anchor_slot && isfinite(metrics[idx].distance)]
                mean_distance = isempty(members) ? 0.0 : mean(m.distance for m in members)
                push!(clusters, Dict(
                    :label => labels[cluster_id],
                    :cluster_id => cluster_id,
                    :count => length(members),
                    :mean_distance => mean_distance
                ))
            end

            store_rows = Tuple{String, Float64, String}[]
            label_by_node = Dict{Int,String}()
            for (idx, metric) in enumerate(metrics)
                label = labels[assignments[idx]]
                label_by_node[metric.node_id] = label
                push!(store_rows, (metric.node_name, metric.distance, label))
            end
            sort!(store_rows, by = first)

            return Dict(
                :clusters => clusters,
                :store_rows => store_rows,
                :labels => labels,
                :label_by_node => label_by_node
            )
        end

        # Consolida estatísticas descritivas de distância e conectividade. É armazenada em dict String->Any para integrar facilmente com relatórios CSV.
        function digest_metrics(metrics::Vector{StoreAccessibility}, anchor_id::Int)
            total = length(metrics)
            reachable = [m for m in metrics if isfinite(m.distance)]
            unreachable = total - length(reachable)
            non_anchor = [m for m in reachable if m.node_id != anchor_id]

            distances = [m.distance for m in non_anchor]
            hops = [m.hop_count for m in non_anchor]

            summary = Dict{String,Any}()
            summary["total_nodes"] = total
            summary["reachable_nodes"] = length(reachable)
            summary["unreachable_nodes"] = unreachable
            summary["reachability_ratio"] = total == 0 ? 0.0 : length(reachable) / total

            summary["mean_distance"] = isempty(distances) ? nothing : mean(distances)
            summary["median_distance"] = isempty(distances) ? nothing : median(distances)
            summary["std_distance"] = isempty(distances) ? nothing : std(distances; corrected = false)
            summary["mean_hops"] = isempty(hops) ? nothing : mean(hops)
            summary["max_hops"] = isempty(hops) ? nothing : maximum(hops)

            summary["max_distance"] = isempty(distances) ? nothing : maximum(distances)
            summary["min_distance"] = isempty(distances) ? nothing : minimum(distances)
            summary["amplitude_distance"] = summary["max_distance"] === nothing || summary["min_distance"] === nothing ?
                                             nothing :
                                             summary["max_distance"] - summary["min_distance"]

            if summary["std_distance"] === nothing || summary["mean_distance"] === nothing || summary["mean_distance"] == 0.0
                summary["dispersion_index"] = nothing
            else
                summary["dispersion_index"] = summary["std_distance"] / summary["mean_distance"]
            end

            farthest = nothing
            closest = nothing
            longest = nothing
            for metric in metrics
                metric.node_id == anchor_id && continue
                !isfinite(metric.distance) && continue

                if farthest === nothing || metric.distance > farthest.distance + ROUTE_TOLERANCE ||
                   (abs(metric.distance - farthest.distance) <= ROUTE_TOLERANCE && metric.node_name < farthest.node_name)
                    farthest = metric
                end

                if closest === nothing || metric.distance < closest.distance - ROUTE_TOLERANCE ||
                   (abs(metric.distance - closest.distance) <= ROUTE_TOLERANCE && metric.node_name < closest.node_name)
                    closest = metric
                end

                if longest === nothing || metric.hop_count > longest.hop_count ||
                   (metric.hop_count == longest.hop_count && metric.node_name < longest.node_name)
                    longest = metric
                end
            end

            summary["farthest_store"] = farthest === nothing ? nothing : Dict(
                "store_id" => farthest.node_id,
                "store_name" => farthest.node_name,
                "distance" => farthest.distance,
                "hop_count" => farthest.hop_count
            )
            summary["closest_store"] = closest === nothing ? nothing : Dict(
                "store_id" => closest.node_id,
                "store_name" => closest.node_name,
                "distance" => closest.distance,
                "hop_count" => closest.hop_count
            )
            summary["longest_path_store"] = longest === nothing ? nothing : Dict(
                "store_id" => longest.node_id,
                "store_name" => longest.node_name,
                "distance" => longest.distance,
                "hop_count" => longest.hop_count
            )

            return summary
        end

        # Aplica regra básica de CSV: duplica aspas internas e encapsula o texto.
        function escape_csv(value::AbstractString)::String
            return "\"" * replace(value, "\"" => "\"\"") * "\""
        end

        # Exporta CSV com as metricas de acessibilidade. Formato compatível com Excel.
        function store_metrics_to_csv(output_dir::AbstractString,
                                      metrics::Vector{StoreAccessibility})::String
            mkpath(output_dir)
            filepath = joinpath(output_dir, "accessibility_metrics.csv")
            open(filepath, "w") do io
                println(io, "store,distance_from_anchor,hop_count,path")
                for metric in metrics
                    distance_txt = isfinite(metric.distance) ? @sprintf("%.2f", metric.distance) : ""
                    hop_txt = isfinite(metric.distance) ? string(metric.hop_count) : ""
                    path_txt = isempty(metric.path_labels) ? "" : join(metric.path_labels, " > ")
                    println(io, string(escape_csv(metric.node_name), ",",
                                       distance_txt, ",",
                                       hop_txt, ",",
                                       escape_csv(path_txt)))
                end
            end
            return filepath
        end

        # Seleciona a âncora via criterio 1-median (menor soma de distâncias). Empates sao quebrados por grau e, na sequencia, por ordem alfabética.
        function choose_anchor(layout::SimpleWeightedGraph, store_names::Vector{String})
            n = nv(layout)
            best_index = 1
            best_sum = Inf
            best_degree = -1
            best_name = ""
            for candidate in 1:n
                distances, _, _ = accumulate_tree_paths(layout, candidate)
                total = sum(distance for distance in distances if isfinite(distance))
                degree_candidate = degree(layout, candidate)
                if total < best_sum - ROUTE_TOLERANCE
                    best_index = candidate
                    best_sum = total
                    best_degree = degree_candidate
                    best_name = store_names[candidate]
                elseif abs(total - best_sum) <= ROUTE_TOLERANCE
                    if degree_candidate > best_degree ||
                       (degree_candidate == best_degree && store_names[candidate] < best_name)
                        best_index = candidate
                        best_sum = total
                        best_degree = degree_candidate
                        best_name = store_names[candidate]
                    end
                end
            end
            return (; index = best_index,
                    name = store_names[best_index],
                    total_distance = best_sum)
        end

        export StoreAccessibility,
               accumulate_tree_paths,
               unwind_path,
               derive_metrics,
               segment_by_distance,
               describe_clusters,
               digest_metrics,
               store_metrics_to_csv,
               choose_anchor,
               ROUTE_TOLERANCE
    end
end

using .LCAUtils
using .MallAccessibility

const CAN_DRAW = let
    try
        @eval using Plots
        true
    catch plot_err
        global __plots_error__ = plot_err
        false
    end
end

# Calcula o peso total da árvore geradora mínima. É bom para deixar claro onde as unidades são acumuladas.
function total_mst_weight(mst::SimpleWeightedGraph)::Float64
    total = 0.0
    for edge in edges(mst)
        total += weight_of(mst, src(edge), dst(edge))
    end
    return total
end

# Gera coordenadas (x, y) para visualizar a MST. É feito uso do DFS para garantir legibilidade com pouco cruzamento de arestas.
function hierarchical_layout(mst::SimpleWeightedGraph, anchor::Int;
                             x_gap::Float64 = 6.0,
                             y_gap::Float64 = 6.0)::Matrix{Float64}
    n = nv(mst)
    visited = falses(n)
    x = zeros(Float64, n)
    y = zeros(Float64, n)
    cursor = Ref(0.0)

    function dfs(store::Int, depth::Int)
        visited[store] && return
        visited[store] = true
        children = sort([nbr for nbr in neighbors(mst, store) if !visited[nbr]])
        if isempty(children)
            cursor[] += 1.0
            x[store] = cursor[]
        else
            child_positions = Float64[]
            for child in children
                dfs(child, depth + 1)
                push!(child_positions, x[child])
            end
            if isempty(child_positions)
                cursor[] += 1.0
                x[store] = cursor[]
            else
                x[store] = mean(child_positions)
            end
        end
        y[store] = -depth
        return nothing
    end

    dfs(anchor, 0)
    x .*= x_gap
    y .*= y_gap
    return hcat(x, y)
end

# Renderiza a MST com pesos e destaque da âncora.
function draw_mst(mst::SimpleWeightedGraph, store_names::Vector{String}, anchor::Int)
    CAN_DRAW || return nothing

    mkpath(REPORT_ROOT)
    coords = hierarchical_layout(mst, anchor)
    x = coords[:, 1]
    y = coords[:, 2]

    plt = plot(; legend = false,
                xticks = nothing,
                yticks = nothing,
                framestyle = :none,
                aspect_ratio = :equal)

    for edge in edges(mst)
        u = src(edge)
        v = dst(edge)
        w = weight_of(mst, u, v)
        plot!(plt, [x[u], x[v]], [y[u], y[v]]; color = :slateblue, linewidth = 2.2)
        midx = (x[u] + x[v]) / 2
        midy = (y[u] + y[v]) / 2
        annotate!(plt, midx, midy, text(@sprintf("%.1f", w), 6, :center))
    end

    others = setdiff(collect(1:length(store_names)), [anchor])
    if !isempty(others)
        scatter!(plt, x[others], y[others]; marker = :circle, ms = 9,
                 color = :royalblue, strokecolor = :royalblue, alpha = 0.95)
    end

    scatter!(plt, [x[anchor]], [y[anchor]]; marker = :star5, ms = 15,
             color = :gold, strokecolor = :black, linewidth = 1.8)

    for idx in eachindex(store_names)
        annotate!(plt, x[idx], y[idx] + 1.0, text(store_names[idx], 7, :center))
    end

    title!(plt, "Árvore Geradora Minima (Kruskal)")
    filepath = joinpath(REPORT_ROOT, "mst_kruskal.pdf")
    savefig(plt, filepath)
    return filepath
end

# Orquestra a pipeline completa: monta grafos, escolhe âncora, calcula métricas, roda clusterizaçao e gera relatos textuais (plots apenas se possível). Foi feita uma função orquestradora para facilitar uso via CLI.
function main(; emit_plots::Bool = CAN_DRAW)
    g_complete, mst_graph, store_names = build_graph_and_mst(STORE_EDGES)

    println(@sprintf("Total de lojas: %d | Arestas originais: %d", nv(g_complete), ne(g_complete)))
    println(@sprintf("Arestas na MST: %d | Peso total da MST: %.2f", ne(mst_graph), total_mst_weight(mst_graph)))

    anchor_info = MallAccessibility.choose_anchor(mst_graph, store_names)
    anchor_id = anchor_info.index
    anchor_name = anchor_info.name
    println()
    println(@sprintf("Loja âncora (criterio 1-median): %s", anchor_name))
    println(@sprintf("Soma das distâncias na MST: %.2f", anchor_info.total_distance))
    println("Nota metodologica: prefiro o 1-median porque privilegia trajetos globais; em empate, uso maior grau e depois ordem alfabetica.")

    println()
    println("Arestas selecionadas pelo Kruskal:")
    for (u_name, v_name, weight) in list_mst_edges(mst_graph, store_names)
        println(@sprintf(" - %-20s <-> %-20s | %.2f", u_name, v_name, weight))
    end

    metrics, distances, parents = MallAccessibility.derive_metrics(mst_graph, store_names, anchor_id)
    summary = MallAccessibility.digest_metrics(metrics, anchor_id)
    tree_stats = tree_measurements(mst_graph)
    anchor_eccentricity = tree_stats.eccentricities[anchor_id]
    center_names = isempty(tree_stats.centers) ? "-" : join(sort(store_names[tree_stats.centers]), ", ")

    metrics_csv = MallAccessibility.store_metrics_to_csv(REPORT_ROOT, metrics)
    total_dist_metrics = sum(m.distance for m in metrics if isfinite(m.distance))
    total_dist_vector = sum(distance for distance in distances if isfinite(distance))
    abs(total_dist_metrics - total_dist_vector) <= MallAccessibility.ROUTE_TOLERANCE ||
        error("Soma de distâncias via métricas difere da obtida pela passagem acumulada.")

    println()
    println("Resumo de acessibilidade:")
    println(@sprintf(" - Alcance: %d/%d lojas (%.1f%%)",
                     summary["reachable_nodes"], summary["total_nodes"], summary["reachability_ratio"] * 100))
    if summary["mean_distance"] !== nothing
        println(@sprintf(" - Distância média: %.2f", summary["mean_distance"]))
    end
    if summary["median_distance"] !== nothing
        println(@sprintf(" - Mediana das distâncias: %.2f", summary["median_distance"]))
    end
    if summary["farthest_store"] !== nothing
        farthest = summary["farthest_store"]
        println(@sprintf(" - Loja mais distante: %s (%.2f)",
                         farthest["store_name"], farthest["distance"]))
    end
    if summary["amplitude_distance"] !== nothing && summary["min_distance"] !== nothing && summary["max_distance"] !== nothing
        println(@sprintf(" - Amplitude de acessibilidade: %.2f - %.2f = %.2f",
                         summary["max_distance"], summary["min_distance"], summary["amplitude_distance"]))
    end
    if summary["std_distance"] !== nothing
        println(@sprintf(" - Desvio padrao das distâncias: %.2f", summary["std_distance"]))
    end
    if summary["dispersion_index"] !== nothing
        println(@sprintf(" - Índice de dispersao: %.2f", summary["dispersion_index"]))
    end
    println(@sprintf(" - Diâmetro da MST: %.2f (entre %s e %s)",
                     tree_stats.diameter, store_names[tree_stats.node_a], store_names[tree_stats.node_b]))
    println(@sprintf(" - Raio da MST: %.2f (centros: %s)", tree_stats.radius, center_names))
    println(@sprintf(" - Excentricidade da âncora %s: %.2f", anchor_name, anchor_eccentricity))
    println("   Observação: interpreto a MST como esqueleto caminhavel do layout; as distâncias são trajetos mínimos nessa árvore.")

    unreachable = [m for m in metrics if !isfinite(m.distance)]
    if isempty(unreachable)
        println("Verificação de conectividade: todas as lojas sao alcançáveis a partir da âncora (grafo conexo).")
    else
        alerta = "[" * join([m.node_name for m in unreachable], ", ") * "]"
        println("ALERTA: lojas inalcançáveis detectadas: $alerta")
    end
    println("Sensibilidade: a MST é conservadora; se existirem atalhos fora da árvore, as distâncias aqui tendem a superestimar levemente o percurso real.")

    dist_map = distances_dict(distances)
    prev_map = parents_dict(parents)

    println()
    println("Exemplo acumulado na MST (distância):")
    for (vertex, value) in sort(collect(dist_map); by = first)
        formatted = isfinite(value) ? @sprintf("%.2f", value) : "Inf"
        println(@sprintf(" - %-20s : %s", store_names[vertex], formatted))
    end
    println("Exemplo acumulado na MST (loja prévia):")
    for (vertex, predecessor) in sort(collect(prev_map); by = first)
        label = predecessor === nothing ? "nil" : store_names[predecessor]
        println(@sprintf(" - %-20s <- %s", store_names[vertex], label))
    end

    println()
    println("Arquivos gerados:")
    println(" - " * metrics_csv)

    println()
    println("Clusterização K-Means (k=2) usando distância a partir da âncora:")
    centroids, assignments = MallAccessibility.segment_by_distance(metrics, anchor_id)
    cluster_summary = MallAccessibility.describe_clusters(metrics, centroids, assignments, anchor_id)
    for (store, distance, label) in cluster_summary[:store_rows]
        println(@sprintf(" - %-20s | dist = %.2f | cluster = %s", store, distance, label))
    end
    println(@sprintf("Centroides: mu0 = %.2f, mu1 = %.2f", centroids[1], centroids[2]))
    threshold = (centroids[1] + centroids[2]) / 2
    gap_percent = centroids[1] == 0.0 ? nothing : ((centroids[2] - centroids[1]) / centroids[1]) * 100
    println(@sprintf("Limiar de separação entre clusters: %.2f", threshold))
    println(@sprintf("Lojas com distância <= %.2f são classificadas como bem posicionadas.", threshold))
    if gap_percent !== nothing
        println(@sprintf("Diferença média entre clusters: %.2f%%", gap_percent))
    end
    println("Resumo por cluster:")
    for info in cluster_summary[:clusters]
        println(@sprintf(" - %s: %d lojas | media = %.2f", info[:label], info[:count], info[:mean_distance]))
    end
    println("Nota: excluí a âncora da estimativa dos centroides para evitar viés; depois a recoloco manualmente no cluster mais proximo.")

    label_by_node = cluster_summary[:label_by_node]
    well_cluster_idx = findfirst(info -> info[:label] == "bem posicionado", cluster_summary[:clusters])
    poor_cluster_idx = findfirst(info -> info[:label] == "mal posicionado", cluster_summary[:clusters])
    non_anchor_labels = [label for (node, label) in label_by_node if node != anchor_id]
    total_non_anchor = length(non_anchor_labels)
    well_ratio = total_non_anchor == 0 ? nothing :
                 (count(==("bem posicionado"), non_anchor_labels) / total_non_anchor) * 100
    poorly_ratio = total_non_anchor == 0 ? nothing :
                   (count(==("mal posicionado"), non_anchor_labels) / total_non_anchor) * 100

    println()
    println("Interpretação:")
    println(@sprintf("As lojas estao %.0f%% conectadas a ancora %s.", summary["reachability_ratio"] * 100, anchor_name))
    if summary["mean_distance"] !== nothing
        println(@sprintf("O índice médio de acessibilidade foi %.2f unidades, sinalizando conectividade geral.", summary["mean_distance"]))
    end
    if well_ratio !== nothing && poorly_ratio !== nothing && well_cluster_idx !== nothing && poor_cluster_idx !== nothing
        println(@sprintf("O K-Means separou %.0f%% das lojas como bem posicionadas (<= %.2f) e %.0f%% como afastadas (media = %.2f).",
                         well_ratio, threshold, poorly_ratio,
                         cluster_summary[:clusters][poor_cluster_idx][:mean_distance]))
    end
    println("Metodologia: trato a MST como corredor estruturante.")

    if emit_plots && CAN_DRAW
        cluster_map_path = draw_cluster_map(mst_graph, store_names, label_by_node, anchor_id)
        line_map_path = draw_distance_strip(metrics, label_by_node, centroids, threshold, anchor_id)
        mst_path = draw_mst(mst_graph, store_names, anchor_id)
        println()
        println("Imagem da MST salva em: " * string(mst_path))
        println("Mapa de posicionamento salvo em: " * string(cluster_map_path))
        println("Gráfico linear de distâncias salvo em: " * string(line_map_path))
    elseif emit_plots
        println()
        println("Plots indisponíveis: " * string(__plots_error__))
    end

    return nothing
end

# Desenha uma linha única com distâncias.
function draw_distance_strip(metrics::Vector{MallAccessibility.StoreAccessibility},
                             label_by_node::Dict{Int,String},
                             centroids::Vector{Float64},
                             threshold::Float64,
                             anchor_id::Int)
    CAN_DRAW || return nothing

    mkpath(REPORT_ROOT)
    palette = Dict("bem posicionado" => "#2ecc71", "mal posicionado" => "#e74c3c")
    data = [(metric.distance, get(label_by_node, metric.node_id, "mal posicionado"), metric.node_name, metric.node_id == anchor_id)
            for metric in metrics if isfinite(metric.distance)]
    isempty(data) && return nothing

    sort!(data, by = first)

    xs = [item[1] for item in data]
    plt = plot(; legend = false,
                xlabel = "Distância na MST",
                ylabel = "",
                yticks = [],
                title = "",
                framestyle = :box,
                ylims = (-0.25, 0.25))

    plot!(plt, [minimum(xs), maximum(xs)], [0.0, 0.0]; color = :black, linewidth = 1.0, label = "")

    for label in keys(palette)
        idxs = findall(item -> item[2] == label, data)
        isempty(idxs) && continue
        scatter!(plt,
                 [data[idx][1] for idx in idxs],
                 zeros(length(idxs));
                 marker = :circle,
                 ms = 6,
                 color = palette[label],
                 markerstrokecolor = palette[label],
                 alpha = 0.85,
                 label = "")
    end

    offset = 0.02
    for (pos, item) in enumerate(data)
        annotate!(plt, item[1], (-1)^pos * offset, text(item[3], 3, :center))
    end

    scatter!(plt, [centroids[1]], [0.0]; ms = 10, marker = :circle, color = "#2ecc71", markerstrokecolor = :black, label = "")
    scatter!(plt, [centroids[2]], [0.0]; ms = 10, marker = :circle, color = "#e74c3c", markerstrokecolor = :black, label = "")
    vline!(plt, [threshold]; color = :black, linewidth = 2, label = "")
    annotate!(plt, centroids[1], 0.18, text(@sprintf("mu0 = %.2f", centroids[1]), :green, 8, :center))
    annotate!(plt, centroids[2], 0.18, text(@sprintf("mu1 = %.2f", centroids[2]), :red, 8, :center))
    annotate!(plt, mean(xs), 0.23, text("Distribuição Linear das Lojas", :black, 10, :center))

    filepath = joinpath(REPORT_ROOT, "store_line_map.pdf")
    savefig(plt, filepath)
    return filepath
end

# Extrai diametro, raio e centros da MST com duas passadas do acumulador DFS.
function tree_measurements(mst::SimpleWeightedGraph)
    first_dists, _, _ = accumulate_tree_paths(mst, 1)
    _, node_a = findmax(first_dists)
    second_dists, _, _ = accumulate_tree_paths(mst, node_a)
    diameter, node_b = findmax(second_dists)
    third_dists, _, _ = accumulate_tree_paths(mst, node_b)
    eccentricities = [max(second_dists[v], third_dists[v]) for v in vertices(mst)]
    radius, _ = findmin(eccentricities)
    centers = [v for v in vertices(mst) if abs(eccentricities[v] - radius) <= MallAccessibility.ROUTE_TOLERANCE]
    return (; diameter, node_a, node_b, eccentricities, radius, centers)
end

# Formata arestas ordenadas por peso para impressão.
function list_mst_edges(mst::SimpleWeightedGraph, store_names::Vector{String})
    formatted = Tuple{String,String,Float64}[]
    for edge in edges(mst)
        u = src(edge)
        v = dst(edge)
        push!(formatted, (store_names[u], store_names[v], weight_of(mst, u, v)))
    end
    sort!(formatted, by = edge -> edge[3])
    return formatted
end

# Converte vetor de distâncias em dicionário (ajuda nos logs).
function distances_dict(distances::Vector{Float64})::Dict{Int,Float64}
    return Dict(idx => distances[idx] for idx in eachindex(distances))
end

# Traduz vetor de predecessores para formato mais legivel.
function parents_dict(parents::Vector{Int})::Dict{Int,Union{Nothing,Int}}
    lookup = Dict{Int,Union{Nothing,Int}}()
    for (idx, parent) in enumerate(parents)
        if parent <= 0 || parent == idx
            lookup[idx] = nothing
        else
            lookup[idx] = parent
        end
    end
    return lookup
end

# Gera mapa colorido com clusters do K-Means, preservando a mesma geometria da MST.
function draw_cluster_map(mst::SimpleWeightedGraph,
                          store_names::Vector{String},
                          label_by_node::Dict{Int,String},
                          anchor::Int)
    CAN_DRAW || return nothing

    mkpath(REPORT_ROOT)
    coords = hierarchical_layout(mst, anchor)
    x = coords[:, 1]
    y = coords[:, 2]

    plt = plot(; legend = false,
                xticks = nothing,
                yticks = nothing,
                framestyle = :none,
                aspect_ratio = :equal)

    for edge in edges(mst)
        u = src(edge)
        v = dst(edge)
        plot!(plt, [x[u], x[v]], [y[u], y[v]]; color = :lightgray, linewidth = 1.5, alpha = 0.7)
    end

    palette = Dict(
        "bem posicionado" => :forestgreen,
        "mal posicionado" => :crimson
    )

    node_colors = Symbol[]
    for node in 1:length(store_names)
        label = get(label_by_node, node, "mal posicionado")
        push!(node_colors, get(palette, label, :gray))
    end

    scatter!(plt, x, y; marker = :circle, ms = 9,
             color = node_colors, strokecolor = node_colors, alpha = 0.95)
    scatter!(plt, [x[anchor]], [y[anchor]];
             marker = :star5, ms = 15, color = :gold, strokecolor = :black, linewidth = 1.6)

    for idx in eachindex(store_names)
        annotate!(plt, x[idx], y[idx] + 1.0, text(store_names[idx], 7, :center))
    end

    title!(plt, "Mapa de posicionamento das lojas (K-Means)")
    filepath = joinpath(REPORT_ROOT, "store_cluster_map.pdf")
    savefig(plt, filepath)
    return filepath
end

main()