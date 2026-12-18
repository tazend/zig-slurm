const std = @import("std");
const err = @import("error.zig");
const SlurmError = err.Error;
const time_t = std.os.linux.time_t;
const JobIdList = std.ArrayList(JobId);
const slurm_allocator = @import("SlurmAllocator.zig").slurm_allocator;
const common = @import("common.zig");
const NoValue = common.NoValue;
const Infinite = common.Infinite;
const CStr = common.CStr;
const BitString = common.BitString;
const db = @import("db.zig");
const slurm = @import("root.zig");
const Step = slurm.Step;
const Allocator = std.mem.Allocator;
const slurmctld = @import("slurmctld.zig");
const JobSubmitDescription = @import("jobdesc.zig").JobSubmitDescription;
const c = slurm.c;

pub const JobId = u32;

pub const JobResources = opaque {};

pub const Job = extern struct {
    account: ?CStr = null,
    accrue_time: time_t,
    admin_comment: ?CStr = null,
    alloc_node: ?CStr = null,
    alloc_sid: u32,
    array_bitmap: ?[*]BitString = null,
    array_job_id: u32,
    array_task_id: u32,
    array_max_tasks: u32,
    array_task_str: ?CStr = null,
    assoc_id: u32,
    batch_features: ?CStr = null,
    batch_flag: u16,
    batch_host: ?CStr = null,
    bitflags: Job.Flags,
    boards_per_node: u16,
    burst_buffer: ?CStr = null,
    burst_buffer_state: ?CStr = null,
    cluster: ?CStr = null,
    cluster_features: ?CStr = null,
    command: ?CStr = null,
    comment: ?CStr = null,
    container: ?CStr = null,
    container_id: ?CStr = null,
    contiguous: u16,
    core_spec: u16,
    cores_per_socket: u16,
    billable_tres: f64,
    cpus_per_task: u16,
    cpu_freq_min: u32,
    cpu_freq_max: u32,
    cpu_freq_gov: u32,
    cpus_per_tres: ?CStr = null,
    cronspec: ?CStr = null,
    deadline: time_t,
    delay_boot: u32,
    dependency: ?CStr = null,
    derived_ec: u32,
    eligible_time: time_t,
    end_time: time_t,
    exc_nodes: ?CStr = null,
    exc_node_inx: ?[*]i32 = null,
    exit_code: u32,
    extra: ?CStr = null,
    failed_node: ?CStr = null,
    features: ?CStr = null,
    fed_origin_str: ?CStr = null,
    fed_siblings_active: u64,
    fed_siblings_active_str: ?CStr = null,
    fed_siblings_viable: u64,
    fed_siblings_viable_str: ?CStr = null,
    gres_detail_cnt: u32,
    gres_detail_str: ?[*]?CStr = null,
    gres_total: ?CStr = null,
    group_id: u32,
    het_job_id: u32,
    het_job_id_set: ?CStr = null,
    het_job_offset: u32,
    job_resrcs: ?*Job.Resources = null,
    job_size_str: ?CStr = null,
    state: Job.State,
    last_sched_eval: time_t,
    licenses: ?CStr = null,
    licenses_allocated: ?CStr = null,
    mail_type: MailFlags,
    mail_user: ?CStr = null,
    max_cpus: u32,
    max_nodes: u32,
    mcs_label: ?CStr = null,
    mem_per_tres: ?CStr = null,
    name: ?CStr = null,
    network: ?CStr = null,
    nodes: ?CStr = null,
    nice: u32,
    node_inx: ?[*]i32 = null,
    ntasks_per_core: u16,
    ntasks_per_tres: u16,
    ntasks_per_node: u16,
    ntasks_per_socket: u16,
    ntasks_per_board: u16,
    num_cpus: u32,
    num_nodes: u32,
    num_tasks: u32,
    oom_kill_step: u16,
    partition: ?CStr = null,
    prefer: ?CStr = null,
    pn_min_memory: u64,
    pn_min_cpus: u16,
    pn_min_tmp_disk: u32,
    preempt_time: time_t,
    preemptable_time: time_t,
    pre_sus_time: time_t,
    priority: u32,
    priority_array: ?[*]u32 = null,
    priority_array_names: ?CStr = null,
    profile: ProfileTypes,
    qos: ?CStr = null,
    reboot: u8,
    req_nodes: ?CStr = null,
    req_node_inx: ?[*]i32 = null,
    req_switch: u32,
    requeue: u16,
    resize_time: time_t,
    restart_cnt: u16,
    resv_name: ?CStr = null,
    resv_ports: ?CStr = null,
    sched_nodes: ?CStr = null,
    selinux_context: ?CStr = null,
    shared: Oversubscription,
    site_factor: u32,
    step_id: Step.ID = .{},
    sockets_per_board: u16,
    sockets_per_node: u16,
    start_time: time_t,
    start_protocol_ver: u16,
    state_desc: ?CStr = null,
    state_reason: State.Reason,
    std_err: ?CStr = null,
    std_in: ?CStr = null,
    std_out: ?CStr = null,
    segment_size: u16 = 0,
    submit_line: ?CStr = null,
    submit_time: time_t,
    suspend_time: time_t,
    system_comment: ?CStr = null,
    time_limit: u32,
    time_min: u32,
    threads_per_core: u16,
    tres_bind: ?CStr = null,
    tres_freq: ?CStr = null,
    tres_per_job: ?CStr = null,
    tres_per_node: ?CStr = null,
    tres_per_socket: ?CStr = null,
    tres_per_task: ?CStr = null,
    tres_req_str: ?CStr = null,
    tres_alloc_str: ?CStr = null,
    user_id: u32,
    user_name: ?CStr = null,
    wait4switch: u32,
    wckey: ?CStr = null,
    work_dir: ?CStr = null,
    job_id: u32 = 0,

    pub const LoadResponse = extern struct {
        last_backfill: time_t,
        last_update: time_t,
        count: u32 = 0,
        items: ?[*]Job = null,

        pub fn deinit(self: *LoadResponse) void {
            c.slurm_free_job_info_msg(self);
        }

        pub const Iterator = common.LoadResponseIterator(Job);

        const methods = common.LoadResponseMethods(Job);
        pub const iter = methods.iter;
        pub const get = methods.get;
        pub const toSlice = methods.toSlice;
    };

    pub const SubmitDescription = JobSubmitDescription;

    pub const Flags = slurm.JobFlags;

    pub const Statistics = struct {
        total_cpu_time: u64 = 0,
        user_cpu_time: u64 = 0,
        system_cpu_time: u64 = 0,
        elapsed_cpu_time: u64 = 0,
        consumed_energy: u64 = 0,
        disk_read: u64 = 0,
        disk_write: u64 = 0,
        page_faults: u64 = 0,
        resident_memory: u64 = 0,
        virtual_memory: u64 = 0,
    };

    pub const State = packed struct(u32) {
        base: Base,
        flags: State.Flags = .{},

        pub const empty: State = .{ .base = .pending };

        pub const Base = enum(u8) {
            pending,
            running,
            suspended,
            complete,
            cancelled,
            failed,
            timeout,
            node_fail,
            preempted,
            boot_fail,
            deadline,
            oom,
            _end,
        };

        pub const Flags = packed struct(u24) {
            launch_failed: bool = false,
            update_job: bool = false,
            requeue: bool = false,
            requeue_hold: bool = false,
            special_exit: bool = false,
            resizing: bool = false,
            configuring: bool = false,
            completing: bool = false,
            stopped: bool = false,
            reconfig_fail: bool = false,
            power_up_node: bool = false,
            revoked: bool = false,
            requeue_fed: bool = false,
            resv_del_hold: bool = false,
            signaling: bool = false,
            stage_out: bool = false,
            // TODO: Consider moving this out of here, ordered after "flags"
            // directly.
            __padding1: u8 = 0,

            const bf_methods = common.BitflagMethods(@This());
            pub const toStr = bf_methods.toStr;
            pub const jsonStringify = bf_methods.jsonStringify;
        };

        pub fn toStr(self: State, allocator: std.mem.Allocator) ![:0]const u8 {
            var base_str: [:0]const u8 = "unknown";
            if (@intFromEnum(self.base) < @intFromEnum(State.Base._end)) {
                base_str = @tagName(self.base);
            }

            const sep = ",";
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

        pub const Reason = enum(u32) {
            wait_no_reason,
            wait_priority,
            wait_dependency,
            wait_resources,
            wait_part_node_limit,
            wait_part_time_limit,
            wait_part_down,
            wait_part_inactive,
            wait_held,
            wait_time,
            wait_licenses,
            wait_assoc_job_limit,
            wait_assoc_resource_limit,
            wait_assoc_time_limit,
            wait_reservation,
            wait_node_not_avail,
            wait_held_user,
            wait_front_end,
            fail_defer,
            fail_down_partition,
            fail_down_node,
            fail_bad_constraints,
            fail_system,
            fail_launch,
            fail_exit_code,
            fail_timeout,
            fail_inactive_limit,
            fail_account,
            fail_qos,
            wait_qos_thres,
            wait_qos_job_limit,
            wait_qos_resource_limit,
            wait_qos_time_limit,
            fail_signal,
            _defunct_wait_34,
            wait_cleaning,
            wait_prolog,
            wait_qos,
            wait_account,
            wait_dep_invalid,
            wait_qos_grp_cpu,
            wait_qos_grp_cpu_min,
            wait_qos_grp_cpu_run_min,
            wait_qos_grp_job,
            wait_qos_grp_mem,
            wait_qos_grp_node,
            wait_qos_grp_sub_job,
            wait_qos_grp_wall,
            wait_qos_max_cpu_per_job,
            wait_qos_max_cpu_mins_per_job,
            wait_qos_max_node_per_job,
            wait_qos_max_wall_per_job,
            wait_qos_max_cpu_per_user,
            wait_qos_max_job_per_user,
            wait_qos_max_node_per_user,
            wait_qos_max_sub_job,
            wait_qos_min_cpu,
            wait_assoc_grp_cpu,
            wait_assoc_grp_cpu_min,
            wait_assoc_grp_cpu_run_min,
            wait_assoc_grp_job,
            wait_assoc_grp_mem,
            wait_assoc_grp_node,
            wait_assoc_grp_sub_job,
            wait_assoc_grp_wall,
            wait_assoc_max_jobs,
            wait_assoc_max_cpu_per_job,
            wait_assoc_max_cpu_mins_per_job,
            wait_assoc_max_node_per_job,
            wait_assoc_max_wall_per_job,
            wait_assoc_max_sub_job,
            wait_max_requeue,
            wait_array_task_limit,
            wait_burst_buffer_resource,
            wait_burst_buffer_staging,
            fail_burst_buffer_op,
            wait_power_not_avail,
            wait_power_reserved,
            wait_assoc_grp_unk,
            wait_assoc_grp_unk_min,
            wait_assoc_grp_unk_run_min,
            wait_assoc_max_unk_per_job,
            wait_assoc_max_unk_per_node,
            wait_assoc_max_unk_mins_per_job,
            wait_assoc_max_cpu_per_node,
            wait_assoc_grp_mem_min,
            wait_assoc_grp_mem_run_min,
            wait_assoc_max_mem_per_job,
            wait_assoc_max_mem_per_node,
            wait_assoc_max_mem_mins_per_job,
            wait_assoc_grp_node_min,
            wait_assoc_grp_node_run_min,
            wait_assoc_max_node_mins_per_job,
            wait_assoc_grp_energy,
            wait_assoc_grp_energy_min,
            wait_assoc_grp_energy_run_min,
            wait_assoc_max_energy_per_job,
            wait_assoc_max_energy_per_node,
            wait_assoc_max_energy_mins_per_job,
            wait_assoc_grp_gres,
            wait_assoc_grp_gres_min,
            wait_assoc_grp_gres_run_min,
            wait_assoc_max_gres_per_job,
            wait_assoc_max_gres_per_node,
            wait_assoc_max_gres_mins_per_job,
            wait_assoc_grp_lic,
            wait_assoc_grp_lic_min,
            wait_assoc_grp_lic_run_min,
            wait_assoc_max_lic_per_job,
            wait_assoc_max_lic_mins_per_job,
            wait_assoc_grp_bb,
            wait_assoc_grp_bb_min,
            wait_assoc_grp_bb_run_min,
            wait_assoc_max_bb_per_job,
            wait_assoc_max_bb_per_node,
            wait_assoc_max_bb_mins_per_job,
            wait_qos_grp_unk,
            wait_qos_grp_unk_min,
            wait_qos_grp_unk_run_min,
            wait_qos_max_unk_per_job,
            wait_qos_max_unk_per_node,
            wait_qos_max_unk_per_user,
            wait_qos_max_unk_mins_per_job,
            wait_qos_min_unk,
            wait_qos_max_cpu_per_node,
            wait_qos_grp_mem_min,
            wait_qos_grp_mem_run_min,
            wait_qos_max_mem_mins_per_job,
            wait_qos_max_mem_per_job,
            wait_qos_max_mem_per_node,
            wait_qos_max_mem_per_user,
            wait_qos_min_mem,
            wait_qos_grp_energy,
            wait_qos_grp_energy_min,
            wait_qos_grp_energy_run_min,
            wait_qos_max_energy_per_job,
            wait_qos_max_energy_per_node,
            wait_qos_max_energy_per_user,
            wait_qos_max_energy_mins_per_job,
            wait_qos_min_energy,
            wait_qos_grp_node_min,
            wait_qos_grp_node_run_min,
            wait_qos_max_node_mins_per_job,
            wait_qos_min_node,
            wait_qos_grp_gres,
            wait_qos_grp_gres_min,
            wait_qos_grp_gres_run_min,
            wait_qos_max_gres_per_job,
            wait_qos_max_gres_per_node,
            wait_qos_max_gres_per_user,
            wait_qos_max_gres_mins_per_job,
            wait_qos_min_gres,
            wait_qos_grp_lic,
            wait_qos_grp_lic_min,
            wait_qos_grp_lic_run_min,
            wait_qos_max_lic_per_job,
            wait_qos_max_lic_per_user,
            wait_qos_max_lic_mins_per_job,
            wait_qos_min_lic,
            wait_qos_grp_bb,
            wait_qos_grp_bb_min,
            wait_qos_grp_bb_run_min,
            wait_qos_max_bb_per_job,
            wait_qos_max_bb_per_node,
            wait_qos_max_bb_per_user,
            wait_qos_max_bb_mins_per_job,
            wait_qos_min_bb,
            fail_deadline,
            wait_qos_max_bb_per_acct,
            wait_qos_max_cpu_per_acct,
            wait_qos_max_energy_per_acct,
            wait_qos_max_gres_per_acct,
            wait_qos_max_node_per_acct,
            wait_qos_max_lic_per_acct,
            wait_qos_max_mem_per_acct,
            wait_qos_max_unk_per_acct,
            wait_qos_max_job_per_acct,
            wait_qos_max_sub_job_per_acct,
            wait_part_config,
            wait_account_policy,
            wait_fed_job_lock,
            fail_oom,
            wait_pn_mem_limit,
            wait_assoc_grp_billing,
            wait_assoc_grp_billing_min,
            wait_assoc_grp_billing_run_min,
            wait_assoc_max_billing_per_job,
            wait_assoc_max_billing_per_node,
            wait_assoc_max_billing_mins_per_job,
            wait_qos_grp_billing,
            wait_qos_grp_billing_min,
            wait_qos_grp_billing_run_min,
            wait_qos_max_billing_per_job,
            wait_qos_max_billing_per_node,
            wait_qos_max_billing_per_user,
            wait_qos_max_billing_mins_per_job,
            wait_qos_max_billing_per_acct,
            wait_qos_min_billing,
            wait_resv_deleted,
            wait_resv_invalid,
            fail_constraints,
            _,

            pub fn hasVal(self: @This()) bool {
                return @intFromEnum(self) != NoValue.u32;
            }

            pub fn toStr(self: State.Reason) []const u8 {
                return @tagName(self);
            }
        };
    };

    pub fn isBatch(self: *const Job) bool {
        return self.batch_flag > 0;
    }

    pub const MemoryPerResource = union(enum) {
        cpu: u64,
        node: u64,
        gpu: u64,
    };

    const MemoryPerResourceError = error{NoValue};
    pub fn memoryPerResource(self: *Job) MemoryPerResourceError!MemoryPerResource {
        const mem = self.pn_min_memory;
        const mem_tres = self.mem_per_tres;

        if (mem != NoValue.u64) {
            return if ((mem & slurm.MEM_PER_CPU) == 0)
                .{ .node = mem }
            else
                .{ .cpu = mem & (~slurm.MEM_PER_CPU) };
        } else if (mem_tres) |v| {
            // TODO: TRES Parser
            _ = v;
            return .{ .gpu = 0 };
        }

        return error.NoValue;
    }

    pub fn deinit(self: *Job) void {
        c.slurm_free_job_info_members(self);
    }

    pub fn memory(self: *Job) u64 {
        const mem = self.memoryPerResource() catch {
            return 0;
        };

        return switch (mem) {
            .cpu => |v| v,
            .node => |v| v,
            .gpu => |v| v,
        };
    }

    pub fn memoryTotal(self: *Job) u64 {
        const mem = self.memoryPerResource() catch {
            return 0;
        };

        // TODO: check for noval
        return switch (mem) {
            .cpu => |v| v * self.num_cpus,
            .node => |v| v * self.num_nodes,
            .gpu => |v| v,
        };
    }

    pub fn batchScript(self: *const Job, allocator: std.mem.Allocator) ![:0]const u8 {
        return try getBatchScript(allocator, self.job_id);
    }

    pub fn getStdioPath(self: *Job, path: ?CStr, buf: []u8) !?[]const u8 {
        return if (c.slurm_expand_job_stdio_fields(path, self)) |p|
            try std.fmt.bufPrint(buf, "{s}", .{std.mem.span(p)})
        else
            null;
    }

    pub fn stdout(self: *Job, allocator: std.mem.Allocator) ![]const u8 {
        var buf: [std.c.PATH_MAX]u8 = undefined;
        const path = try self.stdoutBuf(&buf);
        return allocator.dupe(u8, path);
    }

    pub fn stdoutBuf(self: *Job, buf: []u8) !?[]const u8 {
        return self.getStdioPath(self.std_out, buf);
    }

    pub fn stderr(self: *Job, allocator: std.mem.Allocator) ![]const u8 {
        var buf: [std.c.PATH_MAX]u8 = undefined;
        const path = try self.stderrBuf(&buf);
        return allocator.dupe(u8, path);
    }

    pub fn stderrBuf(self: *Job, buf: []u8) !?[]const u8 {
        return self.getStdioPath(self.std_err, buf);
    }

    pub fn stdin(self: *Job, allocator: std.mem.Allocator) ![]const u8 {
        var buf: [std.c.PATH_MAX]u8 = undefined;
        const path = try self.stdinBuf(&buf);
        return allocator.dupe(u8, path);
    }

    pub fn stdinBuf(self: *Job, buf: []u8) !?[]const u8 {
        return self.getStdioPath(self.std_in, buf);
    }

    const nice_offset = 2147483648;
    pub fn getNice(self: Job) ?i64 {
        return if (self.nice != NoValue.u32)
            @as(i64, self.nice) - nice_offset
        else
            null;
    }

    extern fn difftime(__time1: time_t, __time0: time_t) f64;
    pub fn runTime(self: Job) time_t {
        const job: Job = self;
        const status = self.state;
        var rtime: time_t = 0;
        var etime: time_t = undefined;

        return if (status.base == State.Base.pending or job.start_time == 0)
            rtime
        else if (status.base == State.Base.suspended)
            job.pre_sus_time
        else blk: {
            const is_running = status.base == State.Base.running;
            if (is_running or job.end_time == 0) {
                etime = std.time.timestamp();
            } else etime = job.end_time;

            if (job.suspend_time > 0) {
                rtime = @intFromFloat(difftime(etime, job.suspend_time));
                rtime += job.pre_sus_time;
            } else {
                rtime = @intFromFloat(difftime(etime, job.start_time));
            }

            break :blk rtime;
        };
    }

    pub fn cpuTime(self: Job) time_t {
        return if (self.num_cpus != NoValue.u32)
            self.num_cpus * self.runTime()
        else
            0;
    }

    pub fn arrayTasksWaiting(self: Job) ?[]const u8 {
        return if (self.array_task_str) |tasks|
            return std.mem.sliceTo(tasks, '%')
        else
            null;
    }

    pub fn dependencies(self: Job, allocator: std.mem.Allocator) !?Dependencies {
        return if (self.dependency) |dep|
            try parseDepStr(std.mem.span(dep), allocator)
        else
            null;
    }

    fn parseExitState(exit_code: u32) ExitState {
        if (exit_code == NoValue.u32) return ExitState{};

        return if (std.posix.W.IFSIGNALED(exit_code))
            ExitState{ .code = 0, .signal = std.posix.W.TERMSIG(exit_code) }
        else if (std.posix.W.IFEXITED(exit_code)) blk: {
            var code = std.posix.W.EXITSTATUS(exit_code);
            if (code >= 128) code -= 128;
            break :blk ExitState{ .code = code, .signal = 0 };
        } else ExitState{};
    }

    pub fn exitState(self: Job) ExitState {
        return parseExitState(self.exit_code);
    }

    pub fn derivedExitState(self: Job) ExitState {
        return parseExitState(self.derived_ec);
    }

    pub fn sendSignal(self: Job, signal: u16, flags: SignalFlags) SlurmError!void {
        try slurm.job.sendSignal(self.job_id, signal, flags);
    }

    pub fn cancel(self: Job) SlurmError!void {
        try slurm.job.cancel(self.job_id);
    }

    //  pub fn loadSteps(self: Job) SlurmError!*Step.LoadResponse {
    //      return try slurm.loadStepsForJob(self.job_id);
    //  }

    pub fn @"suspend"(self: Job) SlurmError!void {
        try slurm.job.@"suspend"(self.job_id);
    }

    pub fn unsuspend(self: Job) SlurmError!void {
        try slurm.job.unsuspend(self.job_id);
    }

    pub fn hold(self: Job, mode: HoldMode) SlurmError!void {
        try slurm.job.hold(self.job_id, mode);
    }

    pub fn release(self: Job) SlurmError!void {
        try slurm.job.release(self.job_id);
    }

    pub fn requeuex(self: Job) SlurmError!void {
        try slurm.job.requeue(self.job_id);
    }

    pub fn requeueHold(self: Job) SlurmError!void {
        try slurm.job.requeueHold(self.job_id);
    }

    pub const Resources = opaque {};
};

pub fn cancel(id: JobId) SlurmError!void {
    try sendSignal(id, std.c.SIG.KILL, .{});
}

pub fn sendSignal(id: JobId, signal: u16, flags: SignalFlags) SlurmError!void {
    try err.checkRpc(c.slurm_kill_job(id, signal, flags));
}

pub fn @"suspend"(id: JobId) SlurmError!void {
    try err.checkRpc(c.slurm_suspend(id));
}

pub fn unsuspend(id: JobId) SlurmError!void {
    try err.checkRpc(c.slurm_resume(id));
}

pub fn release(id: JobId) SlurmError!void {
    var changes: Job.SubmitDescription = .initEmpty();
    changes.step_id.job_id = id;
    changes.priority = Infinite.u32;
    try update(&changes);
}

pub fn hold(id: JobId, mode: HoldMode) SlurmError!void {
    var changes: Job.SubmitDescription = .initEmpty();
    changes.priority = 0;
    changes.alloc_sid = @intFromEnum(mode);
    changes.step_id.job_id = id;
    try update(&changes);
}

pub fn update(changes: *Job.SubmitDescription) SlurmError!void {
    try err.checkRpc(c.slurm_update_job(changes));
}

pub fn requeueHold(id: JobId) SlurmError!void {
    const state: Job.State = .{
        .base = .pending,
        .flags = .{ .requeue_hold = true },
    };
    try err.checkRpc(c.slurm_requeue(id, state));
}

pub fn requeue(id: JobId) SlurmError!void {
    try err.checkRpc(c.slurm_requeue(id, .empty));
}

pub fn load() SlurmError!*Job.LoadResponse {
    var resp: ?*Job.LoadResponse = null;
    const flags: slurm.ShowFlags = .full;

    try err.checkRpc(c.slurm_load_jobs(0, &resp, flags));
    return if (resp) |r|
        r
    else
        error.Generic;
}

pub fn loadOne(id: u32) SlurmError!Job {
    var resp: ?*Job.LoadResponse = null;
    const flags: slurm.ShowFlags = .{ .detail = true };

    try err.checkRpc(c.slurm_load_job(&resp, id, flags));

    if (resp) |r| {
        defer r.deinit();
        if (r.count != 1) return error.InvalidJobId;

        // This makes the deinit() above viable, because the deinit function will
        // think there are no Job records to free, since we set this to 0.
        r.count = 0;
        return r.items.?[0];
    } else return error.Generic;
}

pub fn getBatchScript(allocator: std.mem.Allocator, id: JobId) ![:0]const u8 {
    var msg: slurmctld.job_id_msg_t = .{ .id = .{ .job_id = id } };
    var req: slurmctld.slurm_msg_t = .init();
    var resp: slurmctld.slurm_msg_t = .init();

    req.msg_type = .request_batch_script;
    req.data = &msg;

    try err.checkRpc(slurmctld.slurm_send_recv_controller_msg(
        &req,
        &resp,
        db.working_cluster_rec,
    ));

    switch (resp.msg_type) {
        .response_batch_script => {
            const data: ?[*:0]const u8 = @ptrCast(resp.data);
            if (data) |d| {
                const tmp: []const u8 = std.mem.span(d);
                const script = try allocator.dupeZ(u8, tmp);
                slurm_allocator.free(tmp);
                return script;
            } else return error.Generic;
        },
        .response_slurm_rc => {
            const data: ?*slurmctld.return_code_msg_t = @ptrCast(@alignCast(resp.data));
            if (data) |d| {
                defer slurmctld.slurm_free_return_code_msg(d);
                try err.checkRpc(@intCast(d.return_code));
            }
            return error.Generic;
        },
        else => return error.Generic,
    }
}

pub const SignalFlags = packed struct(u16) {
    batch: bool = false,
    array_task: bool = false,
    steps_only: bool = false,
    full: bool = false,
    fed_requeue: bool = false,
    hurry: bool = false,
    oom: bool = false,
    no_sibs: bool = false,
    resv: bool = false,
    no_cron: bool = false, // removed at some point
    no_sig_fail: bool = false,
    jobs_verbose: bool = false,
    cron: bool = false,
    fail_job: bool = false,

    _padding1: u2 = 0,

    pub const no_value: SignalFlags = @bitCast(@as(u16, NoValue.u16));
    const bf_methods = common.BitflagMethods(@This());
    pub const fromSlice = bf_methods.fromSlice;
};

pub const ProfileTypes = packed struct(u32) {
    _padding1: u1 = 0,
    energy: bool = false,
    task: bool = false,
    lustre: bool = false,
    network: bool = false,

    _padding2: u27 = 0,

    pub const all: ProfileTypes = @bitCast(@as(u32, (1 << 32) - 1));
    pub const no_value: ProfileTypes = @bitCast(@as(u32, common.NoValue.u32));

    const bf_methods = common.BitflagMethods(@This());
    pub const jsonStringify = bf_methods.jsonStringify;
    pub const toStr = bf_methods.toStr;
    pub const fromSlice = bf_methods.fromSlice;
    pub const toSlice = bf_methods.toSlice;
};

pub const MailFlags = packed struct(u16) {
    begin: bool = false,
    end: bool = false,
    fail: bool = false,
    requeue: bool = false,
    time100: bool = false,
    time90: bool = false,
    time50: bool = false,
    stage_out: bool = false,
    array_tasks: bool = false,
    invalid_depend: bool = false,

    _padding1: u6 = 0,

    pub const all: MailFlags = @bitCast(@as(u16, (1 << @typeInfo(MailFlags).@"struct".fields.len - 1) - 1));
    pub const no_value: MailFlags = @bitCast(@as(u16, NoValue.u16));

    const bf_methods = common.BitflagMethods(@This());
    pub const jsonStringify = bf_methods.jsonStringify;
    pub const fromSlice = bf_methods.fromSlice;
    pub const toStr = bf_methods.toStr;
};

pub const HoldMode = enum(u32) {
    admin = 1,
    user = 2,
};

pub const Oversubscription = enum(u16) {
    no,
    yes,
    user,
    mcs,
    not_set = NoValue.u16,

    pub fn hasVal(self: Oversubscription) bool {
        return self != Oversubscription.not_set;
    }

    pub fn toStr(self: Oversubscription) []const u8 {
        return if (self.hasVal())
            @tagName(self)
        else
            "no";
    }
};

pub const ExitState = struct {
    code: u32 = 0,
    signal: u32 = 0,
};

pub const DependencyCondition = enum {
    any,
    all,
};

pub const Dependencies = struct {
    after: JobIdList = .empty,
    afterany: JobIdList = .empty,
    afterburstbuffer: JobIdList = .empty,
    aftercorr: JobIdList = .empty,
    afternotok: JobIdList = .empty,
    afterok: JobIdList = .empty,
    singleton: bool = false,
    condition: DependencyCondition = DependencyCondition.any,

    pub fn deinit(self: *Dependencies, allocator: std.mem.Allocator) void {
        self.after.deinit(allocator);
        self.afterany.deinit(allocator);
        self.afterburstbuffer.deinit(allocator);
        self.aftercorr.deinit(allocator);
        self.afternotok.deinit(allocator);
        self.afterok.deinit(allocator);
    }
};

fn parseDepStr(deps: []const u8, allocator: std.mem.Allocator) !?Dependencies {
    const sep = if (std.mem.containsAtLeast(u8, deps, 1, "?")) "?" else ",";
    const condition = if (std.mem.eql(u8, sep, "?")) DependencyCondition.any else DependencyCondition.all;
    var depout = Dependencies{
        .condition = condition,
    };

    // Syntax Rules for dependencies:
    // <type>:<jobid>+<time>(state)
    // <type>:<jobid>(state)
    // singleton(unfulfilled)
    //
    // There is always a state. There is no "fulfilled" state, because
    // fulfilled dependencies are already removed by the slurmctld from the
    // dependency list.
    var iter = std.mem.splitSequence(u8, deps, sep);
    while (iter.next()) |dep| {
        if (std.mem.eql(u8, dep, "singleton")) {
            depout.singleton = true;
            continue;
        }

        var it = std.mem.splitScalar(u8, dep, ':');
        const dep_type = it.first();

        // malformed string
        if (it.peek() == null) continue;

        var jobid: JobId = undefined;
        while (it.next()) |job_and_state| {
            // Ignore the dependency state and the optional "+time" for afterany
            var state_iter = std.mem.splitScalar(u8, job_and_state, '(');
            jobid = try std.fmt.parseUnsigned(JobId, state_iter.first(), 10);
        }

        inline for (std.meta.fields(@TypeOf(depout))) |f| {
            const v = @field(depout, f.name);
            switch (@TypeOf(v)) {
                JobIdList => {
                    if (std.mem.eql(u8, dep_type, f.name)) {
                        try @field(depout, f.name).append(allocator, jobid);
                    }
                },
                else => {},
            }
        }
    }
    return depout;
}

pub const GresEntry = struct {
    name: []const u8 = undefined,
    type: ?[]const u8 = null,
    count: u32 = 1,
    indexes: ?[]const u8 = null,
};

pub const GresParseError = error{
    InvalidIDXFormat,
    MalformedString,
};

pub fn parseGresStr(gres: []const u8) !GresEntry {
    var entry = GresEntry{};
    // gres:gpu:nvidia-a100:2(IDX:0,1)
    if (std.mem.eql(u8, gres, "(null)")) {
        return entry;
    }

    var gres_items = std.mem.splitScalar(u8, gres, ':');

    while (gres_items.next()) |item| {
        if (std.mem.containsAtLeast(u8, item, 1, "gres")) {
            const maybe_name = gres_items.next() orelse return GresParseError.MalformedString;
            entry.name = maybe_name;
        } else entry.name = item;

        //        const item_no_delim = std.mem.trimLeft(u8, item, gres_delim);
        // Check if this item contains (IDX:i,ii,iii)
        //       const has_idx = item_no_delim[item_no_delim.len - 1] == ')';
        //
        // Remaining: nvidia-a100:2(IDX or nvidia-a100:(IDX or nvidia-a100 or 2(IDX
        if (gres_items.next()) |type_or_count| {
            // type_or_count can be:
            // - type
            // - count
            // - count(IDX

            // count_or_idx can be
            // - count
            // - count(IDX
            // - count,gres or count,
            // - (IDX
            // - idxrange),gres (contains start of next item)
            var ci = type_or_count;
            if (gres_items.peek()) |it| {
                if (!std.mem.containsAtLeast(u8, it, 1, "gres") and !std.mem.containsAtLeast(u8, it, 1, ")")) {
                    ci = gres_items.next().?;
                }
            }

            // std.debug.print("ci is: {s}\n", .{ci});
            // std.debug.print("type_or_count is: {s}\n", .{type_or_count});
            // std.debug.print("rest is: {?s}\n", .{gres_items.peek()});
            if (std.mem.containsAtLeast(u8, ci, 1, "(")) {
                // count(IDX or (IDX

                const idx_or_next_entry = gres_items.next() orelse return GresParseError.InvalidIDXFormat;
                if (std.mem.startsWith(u8, ci, "(")) {
                    // (IDX

                    // idxrange),gres or idxrange)
                    entry.indexes = std.mem.sliceTo(idx_or_next_entry, ')');
                } else {
                    // count(IDX
                    entry.count = try std.fmt.parseInt(u32, std.mem.sliceTo(ci, '('), 10);
                    entry.indexes = std.mem.sliceTo(idx_or_next_entry, ')');
                }

                if (!std.mem.eql(u8, type_or_count, ci)) {
                    entry.type = type_or_count;
                }

                continue;
            } else if (std.mem.containsAtLeast(u8, ci, 1, ",")) {
                // count,gres or count, or ,gres
                if (std.mem.startsWith(u8, ci, ",")) {
                    continue;
                } else {
                    entry.count = try std.fmt.parseInt(u32, std.mem.sliceTo(ci, ','), 10);
                }
            } else {
                // type,count
                if (!std.mem.eql(u8, type_or_count, ci)) {
                    entry.count = try std.fmt.parseInt(u32, ci, 10);
                    entry.type = type_or_count;
                } else {
                    entry.count = try std.fmt.parseInt(u32, type_or_count, 10);
                }
            }
        }
    }

    return entry;
}

test "parse_dependencies_from_string" {
    const dep_str1 = "afterany:541(unfulfilled),afterany:542(unfulfilled),afterok:541(unfulfilled),aftercorr:510(failed)";
    const dep1 = try parseDepStr(dep_str1, std.testing.allocator);
    var dep: Dependencies = undefined;

    try std.testing.expect(dep1 != null);

    dep = dep1.?;
    defer dep.deinit(std.testing.allocator);
    try std.testing.expect(dep.afterany.items.len == 2);
    try std.testing.expect(dep.afterok.items.len == 1);
    try std.testing.expect(dep.afternotok.items.len == 0);
    try std.testing.expect(dep.aftercorr.items.len == 1);
    try std.testing.expect(dep.afterburstbuffer.items.len == 0);
    try std.testing.expect(dep.after.items.len == 0);
    try std.testing.expect(dep.singleton == false);
    try std.testing.expect(dep.condition == DependencyCondition.all);

    const afterany_expected_jobs = [_]u32{ 541, 542 };
    try std.testing.expectEqualSlices(u32, &afterany_expected_jobs, dep.afterany.items);

    const afterok_expected_jobs = [_]u32{541};
    try std.testing.expectEqualSlices(u32, &afterok_expected_jobs, dep.afterok.items);

    const aftercorr_expected_jobs = [_]u32{510};
    try std.testing.expectEqualSlices(u32, &aftercorr_expected_jobs, dep.aftercorr.items);
}

test "State.toStr" {
    const s: Job.State = .{ .base = .running, .flags = .{ .requeue = true, .requeue_hold = true }, };
    const s_str = try s.toStr(std.testing.allocator);
    defer std.testing.allocator.free(s_str);
    try std.testing.expectEqualSlices(u8, "running,requeue,requeue_hold", s_str);
}

test "parseGresStr" {
    const s = "gpu:nvidia-a100:2(IDX:0,1)";
    const entry = try parseGresStr(s);
    try std.testing.expect(entry.type != null);
    try std.testing.expect(entry.indexes != null);
    try std.testing.expectEqualSlices(u8, "nvidia-a100", entry.type.?);
    try std.testing.expectEqualSlices(u8, "gpu", entry.name);
    try std.testing.expectEqualSlices(u8, "0,1", entry.indexes.?);
    try std.testing.expect(entry.count == 2);

    const s2 = "gres:gpu:10(IDX:0,1)";
    const entry2 = try parseGresStr(s2);
    try std.testing.expect(entry2.type == null);
    try std.testing.expect(entry2.indexes != null);
    try std.testing.expectEqualSlices(u8, "gpu", entry2.name);
    try std.testing.expectEqualSlices(u8, "0,1", entry2.indexes.?);
    try std.testing.expect(entry2.count == 10);

    const s3 = "gres:gpu:nvidia-a100:20";
    const entry3 = try parseGresStr(s3);
    try std.testing.expect(entry3.type != null);
    try std.testing.expect(entry3.indexes == null);
    try std.testing.expectEqualSlices(u8, "gpu", entry3.name);
    try std.testing.expectEqualSlices(u8, "nvidia-a100", entry3.type.?);
    try std.testing.expect(entry3.count == 20);

    const s4 = "gres:gpu:30,";
    const entry4 = try parseGresStr(s4);
    try std.testing.expect(entry4.type == null);
    try std.testing.expect(entry4.indexes == null);
    try std.testing.expectEqualSlices(u8, "gpu", entry4.name);
    try std.testing.expect(entry4.count == 30);
}
