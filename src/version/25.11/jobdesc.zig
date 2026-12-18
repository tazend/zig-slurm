const std = @import("std");
const err = @import("error.zig");
const SlurmError = err.Error;
const time_t = std.os.linux.time_t;
const slurm_allocator = @import("SlurmAllocator.zig").slurm_allocator;
const common = @import("common.zig");
const NoValue = common.NoValue;
const Infinite = common.Infinite;
const CStr = common.CStr;
const BitString = common.BitString;
const db = @import("db.zig");
const slurm = @import("root.zig");
const Allocator = std.mem.Allocator;
const Step = slurm.Step;
const c = slurm.c;
const uid_t = std.c.uid_t;
const gid_t = std.c.gid_t;
const max_path_bytes = std.fs.max_path_bytes;

const AUTH_NOBODY: u32 = 99;

pub const JobSubmitDescription = extern struct {
    account: ?CStr = null,
    acctg_freq: ?CStr = null,
    admin_comment: ?CStr = null,
    alloc_node: ?CStr = null,
    alloc_resp_port: u16 = 0,
    alloc_tls_cert: ?CStr = null,
    alloc_sid: u32 = NoValue.u32,
    argc: u32 = 0,
    argv: ?[*]?CStr = null,
    array_inx: ?CStr = null,
    array_bitmap: ?[*]BitString = null,
    batch_features: ?CStr = null,
    begin_time: time_t = 0,
    bitflags: u64 = 0,
    burst_buffer: ?CStr = null,
    clusters: ?CStr = null,
    cluster_features: ?CStr = null,
    comment: ?CStr = null,
    contiguous: u16 = NoValue.u16,
    container: ?CStr = null,
    container_id: ?CStr = null,
    core_spec: u16 = NoValue.u16,
    cpu_bind: ?CStr = null,
    cpu_bind_type: u16 = NoValue.u16,
    cpu_freq_min: u32 = NoValue.u32,
    cpu_freq_max: u32 = NoValue.u32,
    cpu_freq_gov: u32 = NoValue.u32,
    cpus_per_tres: ?CStr = null,
    crontab_entry: ?*anyopaque = null,
    deadline: time_t = 0,
    delay_boot: u32 = NoValue.u32,
    dependency: ?CStr = null,
    end_time: time_t = 0,
    environment: ?[*:null]?[*:0]u8 = null,
    env_hash: slurm.Hash = .{},
    env_size: u32 = 0,
    exc_nodes: ?CStr = null,
    extra: ?CStr = null,
    features: ?CStr = null,
    fed_siblings_active: u64 = 0,
    fed_siblings_viable: u64 = 0,
    group_id: u32 = AUTH_NOBODY,
    het_job_offset: u32 = 0,
    id: ?*anyopaque = null,
    immediate: u16 = 0,
    job_id_str: ?CStr = null,
    job_size_str: ?CStr = null,
    kill_on_node_fail: u16 = NoValue.u16,
    licenses: ?CStr = null,
    licenses_tot: ?CStr = null,
    mail_type: slurm.job.MailFlags = .no_value,
    mail_user: ?CStr = null,
    mcs_label: ?CStr = null,
    mem_bind: ?CStr = null,
    mem_bind_type: u16 = NoValue.u16,
    mem_per_tres: ?CStr = null,
    name: ?CStr = null,
    network: ?CStr = null,
    nice: u32 = NoValue.u32,
    num_tasks: u32 = NoValue.u32,
    oom_kill_step: u16 = NoValue.u16,
    open_mode: u8 = 0,
    origin_cluster: ?CStr = null,
    other_port: u16 = 0,
    overcommit: u8 = NoValue.u8,
    partition: ?CStr = null,
    plane_size: u16 = NoValue.u16,
    prefer: ?CStr = null,
    priority: u32 = NoValue.u32,
    profile: slurm.job.ProfileTypes = .no_value,
    qos: ?CStr = null,
    reboot: u16 = NoValue.u16,
    resp_host: ?CStr = null,
    restart_cnt: u16 = 0,
    req_nodes: ?CStr = null,
    requeue: u16 = NoValue.u16,
    reservation: ?CStr = null,
    resv_port_cnt: u16 = 0,
    script: ?CStr = null,
    script_buf: ?*anyopaque = null,
    script_hash: slurm.Hash = .{},
    shared: slurm.job.Oversubscription = .not_set,
    site_factor: u32 = NoValue.u32,
    spank_job_env: ?[*]?CStr = null,
    spank_job_env_size: u32 = 0,
    step_id: Step.ID = .{},
    submit_line: ?CStr = null,
    task_dist: slurm.TaskDistribution = .no_value,
    time_limit: u32 = NoValue.u32,
    time_min: u32 = NoValue.u32,
    tres_bind: ?CStr = null,
    tres_freq: ?CStr = null,
    tres_per_job: ?CStr = null,
    tres_per_node: ?CStr = null,
    tres_per_socket: ?CStr = null,
    tres_per_task: ?CStr = null,
    user_id: u32 = AUTH_NOBODY,
    wait_all_nodes: u16 = NoValue.u16,
    warn_flags: slurm.job.SignalFlags = .{},
    warn_signal: u16 = 0,
    warn_time: u16 = 0,
    work_dir: ?CStr = null,
    cpus_per_task: u16 = NoValue.u16,
    min_cpus: u32 = NoValue.u32,
    max_cpus: u32 = NoValue.u32,
    min_nodes: u32 = NoValue.u32,
    max_nodes: u32 = NoValue.u32,
    boards_per_node: u16 = NoValue.u16,
    sockets_per_board: u16 = NoValue.u16,
    sockets_per_node: u16 = NoValue.u16,
    cores_per_socket: u16 = NoValue.u16,
    threads_per_core: u16 = NoValue.u16,
    ntasks_per_node: u16 = NoValue.u16,
    ntasks_per_socket: u16 = NoValue.u16,
    ntasks_per_core: u16 = NoValue.u16,
    ntasks_per_board: u16 = 0,
    ntasks_per_tres: u16 = NoValue.u16,
    pn_min_cpus: u16 = NoValue.u16,
    pn_min_memory: u64 = NoValue.u64,
    pn_min_tmp_disk: u32 = NoValue.u32,
    req_context: ?CStr = null,
    req_switch: u32 = NoValue.u32,
    segment_size: u16 = 0,
    selinux_context: ?CStr = null,
    std_err: ?CStr = null,
    std_in: ?CStr = null,
    std_out: ?CStr = null,
    tres_req_cnt: ?[*]u64 = null,
    wait4switch: u32 = NoValue.u32,
    wckey: ?CStr = null,
    x11: u16 = 0,
    x11_magic_cookie: ?CStr = null,
    x11_target: ?CStr = null,
    x11_target_port: u16 = 0,

    pub const Response = extern struct {
        step_id: Step.ID,
        error_code: u32,
        job_submit_user_msg: ?CStr = null,

        pub fn deinit(self: *Response) void {
            c.slurm_free_submit_response_response_msg(self);
        }
    };

    pub fn initEmpty() JobSubmitDescription {
        var job: JobSubmitDescription= .{};
        c.slurm_init_job_desc_msg(&job);
        return job;
    }

    pub fn initDefault(allocator: std.mem.Allocator) !JobSubmitDescription {
        var job: JobSubmitDescription= .{};
        c.slurm_init_job_desc_msg(&job);

        var buf: [max_path_bytes:0]u8 = undefined;
        const cwd = try std.process.getCwd(&buf);

        job.work_dir = try allocator.dupeZ(u8, cwd);

        var env_count: u32 = 0;
        while (std.c.environ[env_count] != null) : (env_count += 1) {}
        const envp = std.c.environ[0..env_count :null];

        job.environment = envp;
        job.env_size = env_count;

        return job;
    }

    pub fn submit(self: *JobSubmitDescription) SlurmError!*Response {
        var resp: ?*JobSubmitDescription.Response = null;

        try err.checkRpc(c.slurm_submit_batch_job(self, &resp));

        if (resp) |r| {
            //defer r.deinit();
            return r;
        } else return error.Generic;
    }

    pub const AllocationResponse = extern struct {
        account: ?CStr = null,
        batch_host: ?CStr = null,
        cpu_freq_min: u32 = 0,
        cpu_freq_max: u32 = 0,
        cpu_freq_gov: u32 = 0,
        cpus_per_node: ?[*]u16 = null,
        cpu_count_reps: ?[*]u32 = null,
        env_size: u32 = 0,
        environment: ?[*]?CStr = null,
        error_code: u32 = 0,
        gid: gid_t = 0,
        group_name: ?CStr = null,
        job_submit_user_msg: ?CStr = null,
        node_cnt: u32 = 0,
        node_list: ?CStr = null,
        ntasks_per_board: u16 = 0,
        ntasks_per_core: u16 = 0,
        ntasks_per_tres: u16 = 0,
        ntasks_per_socket: u16 = 0,
        num_cpu_groups: u32 = 0,
        partition: ?CStr = null,
        pn_min_memory: u64 = 0,
        qos: ?CStr = null,
        resv_name: ?CStr = null,
        segment_size: u16 = 0,
        start_protocol_ver: u16 = 0,
        step_id: Step.ID,
        tres_per_node: ?CStr = null,
        tres_per_task: ?CStr = null,
        uid: uid_t = 0,
        user_name: ?CStr = null,
        working_cluster_rec: ?*anyopaque = null,
    };
};
