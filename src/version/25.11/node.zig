const std = @import("std");
const err = @import("error.zig");
const Error = @import("error.zig").Error;
const time_t = std.posix.time_t;
const common = @import("common.zig");
const parseCStr = common.parseCStr;
const NoValue = common.NoValue;
const Infinite = common.Infinite;
const CStr = common.CStr;
const slurm = @import("root.zig");
const c = slurm.c;
const AccountingGatherEnergy = slurm.AccountingGatherEnergy;

pub const Node = extern struct {
    alloc_cpus: u16 = 0,
    alloc_memory: u64 = 0,
    alloc_tres_fmt_str: ?CStr = null,
    arch: ?CStr = null,
    bcast_address: ?CStr = null,
    boards: u16 = 0,
    boot_time: time_t = 0,
    cert_flags: CertFlags,
    cert_last_renewal: time_t = 0,
    cluster_name: ?CStr = null,
    cores: u16 = 0,
    core_spec_cnt: u16 = 0,
    cpu_bind: slurm.CPUBinding(u32),
    cpu_load: u32 = 0,
    free_mem: u64 = 0,
    cpus: u16 = 0,
    cpus_efctv: u16 = 0,
    cpu_spec_list: ?CStr = null,
    energy: ?*AccountingGatherEnergy = null,
    extra: ?CStr = null,
    features: ?CStr = null,
    features_act: ?CStr = null,
    gres: ?CStr = null,
    gres_drain: ?CStr = null,
    gres_used: ?CStr = null,
    instance_id: ?CStr = null,
    instance_type: ?CStr = null,
    last_busy: time_t = 0,
    mcs_label: ?CStr = null,
    mem_spec_limit: u64 = 0,
    name: ?CStr = null,
    next_state: State,
    node_addr: ?CStr = null,
    node_hostname: ?CStr = null,
    state: State,
    os: ?CStr = null,
    owner: u32 = 0,
    parameters: ?CStr = null,
    partitions: ?CStr = null,
    port: u16 = 0,
    real_memory: u64 = 0,
    res_cores_per_gpu: u16 = 0,
    gpu_spec: ?CStr = null,
    comment: ?CStr = null,
    reason: ?CStr = null,
    reason_time: time_t = 0,
    reason_uid: u32 = 0,
    resume_after: time_t = 0,
    resv_name: ?CStr = null,
    slurmd_start_time: time_t = 0,
    sockets: u16 = 0,
    threads: u16 = 0,
    tmp_disk: u32 = 0,
    topology_str: ?CStr = null,
    weight: u32 = 0,
    tres_fmt_str: ?CStr = null,
    version: ?CStr = null,

    pub const LoadResponse = extern struct {
        last_update: time_t,
        count: u32,
        items: ?[*]Node,

        pub fn deinit(self: *LoadResponse) void {
            c.slurm_free_node_info_msg(self);
        }

        pub const Iterator = common.LoadResponseIterator(Node);

        const methods = common.LoadResponseMethods(Node);
        pub const iter = methods.iter;
        pub const get = methods.get;
        pub const toSlice = methods.toSlice;
    };

    pub const Updatable = extern struct {
        comment: ?CStr = null,
        cpu_bind: slurm.CPUBinding(u32) = .{},
        cert_token: ?CStr = null,
        extra: ?CStr = null,
        features: ?CStr = null,
        features_act: ?CStr = null,
        gres: ?CStr = null,
        instance_id: ?CStr = null,
        instance_type: ?CStr = null,
        address: ?CStr = null,
        hostname: ?CStr = null,
        names: ?CStr = null,
        state: State = .none,
        reason: ?CStr = null,
        reason_uid: u32 = 0,
        resume_after: u32 = NoValue.u32,
        topology: ?CStr = null,
        weight: u32 = NoValue.u32,
    };

    pub fn deinit(self: *Node) void {
        c.slurm_free_node_info_members(self);
    }

    pub const Features = struct {
        available: ?[]const u8 = null,
        active: ?[]const u8 = null,
    };

    pub const Host = struct {
        address: ?[]const u8,
        name: ?[]const u8,
        port: u16 = 6818,
        os: ?[]const u8,
        architecture: ?[]const u8,
        boot_time: time_t = 0,
    };

    pub const Memory = struct {
        real: u128 = 0,
        free: u128 = 0,
        idle: u128 = 0,
        allocated: u128 = 0,
    };

    pub const CPU = struct {
        allocated: u16 = 0,
        effective: u16 = 0,
        total: u16 = 0,
        idle: u16 = 0,
    };

    pub const Utilization = struct {
        alloc_cpus: u16 = 0,
        effective_cpus: u16 = 0,
        total_cpus: u16 = 0,
        idle_cpus: u16 = 0,
        real_memory: u128 = 0,
        free_memory: u128 = 0,
        idle_memory: u128 = 0,
        alloc_memory: u128 = 0,

        fn fromNode(node: *Node) Utilization {
            var util = Utilization{};
            util.alloc_memory += node.alloc_memory;
            util.alloc_cpus += node.alloc_cpus;
            util.total_cpus += node.cpus;
            util.effective_cpus += node.cpus_efctv;
            util.idle_cpus += util.effective_cpus - util.alloc_cpus;
            util.real_memory += node.real_memory;
            util.free_memory += node.free_mem;
            util.idle_memory += util.real_memory - util.alloc_memory;

            return util;
        }

        pub fn add(self: *Utilization, other: Utilization) void {
            self.alloc_memory += other.alloc_memory;
            self.alloc_cpus += other.alloc_cpus;
            self.total_cpus += other.total_cpus;
            self.effective_cpus += other.effective_cpus;
            self.idle_cpus += other.idle_cpus;
            self.real_memory += other.real_memory;
            self.free_memory += other.free_memory;
            self.idle_memory += other.idle_memory;
        }

        pub fn fromNodes(node_resp: *Node.LoadResponse) Utilization {
            var util = Utilization{};

            var node_iter = node_resp.iter();
            while (node_iter.next()) |node| {
                const node_util = Utilization.fromNode(node);
                util.add(node_util);
            }
            return util;
        }

        pub fn groupByNode(node_resp: *Node.LoadResponse, allocator: std.mem.Allocator) !std.StringHashMap(Utilization) {
            var out = std.StringHashMap(Utilization).init(allocator);

            var node_iter = node_resp.iter();
            while (node_iter.next()) |node| {
                const util = Utilization.fromNode(node);
                if (parseCStr(node.name)) |name| {
                    try out.put(name, util);
                }
            }
            return out;
        }
    };

    pub fn utilization(self: *Node) Utilization {
        return Utilization.fromNode(self);
    }

    pub inline fn idleCpus(self: Node) u16 {
        // TODO: check for NOVAL
        return self.cpus_efctv - self.alloc_cpus;
    }

    pub inline fn idleMemory(self: Node) u64 {
        // TODO: check for NOVAL
        return self.real_memory - self.alloc_memory;
    }

    pub fn delete(self: Node) !void {
        if (self.name) |name| {
            try slurm.node.deleteByName(std.mem.span(name));
        }
    }

    pub fn update(self: Node, changes: *Updatable) !void {
        if (self.name) |name| {
            changes.names = std.mem.span(name);
            try slurm.node.update(changes.*);
        }
    }

    pub const CertFlags = packed struct(u16) {
        token_set: bool = false,
        _: u15 = 0,

        const _bf_methods = common.BitflagMethods(@This());
        pub const toStr = _bf_methods.toStr;
        pub const jsonStringify = _bf_methods.jsonStringify;
        pub const fromSlice = _bf_methods.fromSlice;
        pub const toSlice = _bf_methods.toSlice;
    };

    pub const State = packed struct(u32) {
        base: Base = .unknown,
        flags: Flags = .{},

        pub const empty: State = .{ .base = .unknown };
        pub const none: State = @bitCast(@as(u32, NoValue.u32));
        pub const down: State = .{ .base = .down };
        pub const idle: State = .{ .base = .idle };
        pub const allocated: State = .{ .base = .allocated };
        pub const mixed: State = .{ .base = .mixed };
        pub const future: State = .{ .base = .future };

        pub const Base = enum(u4) {
            unknown,
            down,
            idle,
            allocated,
            err,
            mixed,
            future,
            _end,
            _,
        };

        pub const Flags = packed struct(u28) {
            external: bool = false,
            reservation: bool = false,
            undrain: bool = false,
            cloud: bool = false,
            resuming: bool = false,
            drain: bool = false,
            completing: bool = false,
            not_responding: bool = false,
            powered_down: bool = false,
            fail: bool = false,
            powering_up: bool = false,
            maint: bool = false,
            reboot_requested: bool = false,
            reboot_cancel: bool = false,
            powering_down: bool = false,
            dynamic_future: bool = false,
            reboot_issued: bool = false,
            planned: bool = false,
            invalid_reg: bool = false,

            power_down: bool = false,
            power_up: bool = false,
            power_drain: bool = false,
            dynamic_norm: bool = false,
            blocked: bool = false,
            _padding1: u4 = 0,

            const _bf_methods = common.BitflagMethods(@This());

            pub const toStr = _bf_methods.toStr;
            pub const jsonStringify = _bf_methods.jsonStringify;
            pub const fromSlice = _bf_methods.fromSlice;
            pub const toSlice = _bf_methods.toSlice;
        };

        pub fn toSlice(self: State, allocator: std.mem.Allocator) ![]const []const u8 {
            const flag_fields = std.meta.fields(State.Flags);
            var buf: [1 + flag_fields.len][]const u8 = undefined;
            buf[0] = @tagName(self.base);

            var idx: usize = 1;
            inline for (flag_fields) |field| {
                if (field.type == bool and @field(self.flags, field.name)) {
                    buf[idx] = field.name;
                    idx += 1;
                }
            }
            return allocator.dupe([]const u8, buf[0..idx]);
        }

        pub fn jsonStringify(self: *const @This(), jw: anytype) !void {
            try jw.beginObject();
            try jw.objectField("base");
            var base_str: [:0]const u8 = "unknown";
            if (@intFromEnum(self.base) < @intFromEnum(State.Base._end)) {
                base_str = @tagName(self.base);
            }
            try jw.write(base_str);

            try jw.objectField("flags");
            try jw.write(self.flags);
            try jw.endObject();
        }

        pub fn toStr(self: State, allocator: std.mem.Allocator) ![:0]const u8 {
            var base_str: [:0]const u8 = "invalid";
            if (@intFromEnum(self.base) < @intFromEnum(State.Base._end)) {
                base_str = @tagName(self.base);
            }

            const sep = "+";
            const flag_str: []const u8 = try self.flags.toStr(allocator, sep);
            defer allocator.free(flag_str);

            const size = blk: {
                var i = base_str.len;
                if (flag_str.len != 0) i += sep.len + flag_str.len;

                break :blk i;
            };

            const slice = try allocator.allocSentinel(u8, size, 0);
            @memcpy(slice[0..base_str.len], base_str);

            if (flag_str.len != 0) {
                @memcpy(slice[base_str.len..][0..sep.len], sep);
                @memcpy(slice[base_str.len + sep.len ..][0..flag_str.len], flag_str);
            }

            return slice;
        }
    };
};

pub fn update(update_msg: Node.Updatable) !void {
    try err.checkRpc(c.slurm_update_node(@constCast(&update_msg)));
}

pub fn delete(update_msg: Node.Updatable) !void {
    try err.checkRpc(c.slurm_delete_node(@constCast(&update_msg)));
}

pub fn deleteByName(names: [:0]const u8) !void {
    const msg: Node.Updatable = .{ .names = names };
    try delete(msg);
}

pub fn loadOne(name: [:0]const u8) Error!Node {
    var resp = try _loadNodes(.single, name);
    defer resp.deinit();

    if (resp.count != 1) return error.InvalidNodeName;

    // This makes the deinit() above viable, because the deinit function will
    // think there are no Node records to free, since we set this to 0.
    resp.count = 0;
    return resp.items.?[0];
}

pub fn load() Error!*Node.LoadResponse {
    return _loadNodes(.all, null);
}

const LoadMode = enum {
    single,
    all,
};

fn _loadNodes(mode: LoadMode, name: ?CStr) Error!*Node.LoadResponse {
    var node_resp: ?*Node.LoadResponse = null;
    var flags: slurm.ShowFlags = .full;
    flags.mixed = true;

    switch (mode) {
        .all => try err.checkRpc(c.slurm_load_node(0, &node_resp, flags)),
        .single => try err.checkRpc(c.slurm_load_node_single(&node_resp, name.?, flags)),
    }

    // Make sure we actually have something valid.
    const resp = if (node_resp) |nr|
        nr
    else
        // TODO: Better error
        return error.Generic;

    const part_resp = try slurm.partition.load();
    defer part_resp.deinit();

    c.slurm_populate_node_partitions(resp, part_resp);

    if (flags.mixed) _check_mixed_state(resp);

    return resp;
}

fn _check_mixed_state(resp: *Node.LoadResponse) void {
    var node_iter = resp.iter();
    while (node_iter.next()) |n| {
        if (n.name == null) continue;

        const idle_cpus = n.idleCpus();
        if (idle_cpus > 0 and idle_cpus < n.cpus_efctv) {
            n.state.base = .mixed;
            continue;
        }

        const alloc_tres = n.alloc_tres_fmt_str;
        if (alloc_tres != null and idle_cpus == n.cpus_efctv) {
            n.state.base = .mixed;
        }
    }
}
