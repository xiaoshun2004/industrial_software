create table components
(
    id                 int auto_increment
        primary key,
    name               varchar(255) not null,
    version            varchar(255) not null,
    size               varchar(255) not null,
    description        varchar(255) not null,
    dynamics_direction varchar(255) null,
    module_type        varchar(255) null,
    resource_type      varchar(255) null
)
    collate = utf8mb4_unicode_ci;

create table internal_force_solution_attributes
(
    internal_force_solution_id          int auto_increment
        primary key,
    internal_force_solution_name        varchar(255) not null,
    op2_file_path                       varchar(255) not null,
    internal_force_solution_description text         null,
    internal_force_solution_type        varchar(50)  not null
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index internal_force_solution_name
    on internal_force_solution_attributes (internal_force_solution_name);

create table license_apply
(
    request_id    varchar(255) not null comment '证书申请编号'
        primary key,
    mac_address   varchar(32)  not null comment '设备的Mac地址',
    status        varchar(32)  not null comment '证书的申请状态',
    license_path  varchar(255) null comment '证书返回地址',
    module_id     varchar(32)  not null comment '模块的名称（冲击、多体、结构）',
    category_id   varchar(32)  not null comment '模块功能性标识（前后处理器、求解器）',
    valid_from    datetime     not null comment '证书的开始时间',
    valid_to      datetime     not null comment '证书到期时间',
    usage_count   int          null comment '证书可使用次数',
    created_at    datetime     not null comment '申请创建时间',
    user_name     varchar(255) not null comment '申请人的名称',
    customer_name varchar(255) null comment '客户名称（公司）',
    license_no    varchar(63)  null comment '证书编号',
    user_id       int          not null comment '证书关联的用户ID'
)
    comment '证书申请表';

create index license_apply_user_id_index
    on license_apply (user_id)
    comment '证书关联用户索引';

create table load_spectrum_attributes
(
    load_spectrum_id          int auto_increment
        primary key,
    load_spectrum_name        varchar(255) not null,
    load_spectrum_file_path   varchar(255) not null,
    load_spectrum_description text         null,
    load_spectrum_type        varchar(50)  not null,
    constraint load_spectrum_name
        unique (load_spectrum_name)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create table material_attributes
(
    material_attributes_id int auto_increment
        primary key,
    density                float null,
    youngs_modulus         float null,
    poisson_ratio          float null,
    yield_strength         float null,
    tensile_strength       float null,
    fracture_toughness     float null
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create table mesh_attributes
(
    mesh_attributes_id     int auto_increment
        primary key,
    mesh_type              int          null,
    node_coordinates       varchar(255) null,
    material_attributes_id int          not null,
    constraint mesh_attributes_ibfk_1
        foreign key (material_attributes_id) references material_attributes (material_attributes_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index material_attributes_id
    on mesh_attributes (material_attributes_id);

create index mesh_type
    on mesh_attributes (mesh_type);

create table mod_users
(
    user_id         int auto_increment
        primary key,
    username        varchar(255)  not null,
    password        varchar(255)  not null,
    permission      int           not null,
    phone           varchar(20)   null,
    version         int default 0 null,
    task_permission int default 0 null comment '组内权限：0-普通成员，1-组管理员',
    constraint username
        unique (username)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create table license_result_info
(
    license_id   int auto_increment comment '唯一证书生成编号'
        primary key,
    license_name varchar(255)         null comment '生成证书的名称',
    tool_type    varchar(20)          not null comment '证书授权的工具类型（求解器/前处理器/后处理器）',
    license_path varchar(255)         not null comment '.lic文件的存储路径',
    user_id      int                  not null comment '证书归属的用户编号',
    create_time  datetime             not null comment '证书生成的时间',
    expire_time  datetime             not null comment '证书过期时间',
    status       tinyint(1) default 1 not null comment '证书的当前状态',
    constraint license_result_mod_users_user_id_fk
        foreign key (user_id) references mod_users (user_id)
            on update cascade on delete cascade
)
    comment '存储证书生成信息';

create table mod_base_attributes
(
    base_id            int auto_increment
        primary key,
    device_name        varchar(255) not null,
    device_description text         null,
    creator            int          not null,
    constraint mod_base_attributes_ibfk_1
        foreign key (creator) references mod_users (user_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index creator
    on mod_base_attributes (creator);

create table mod_user_authorizations
(
    authorization_id  int auto_increment
        primary key,
    user_id           int         not null,
    role              varchar(50) not null,
    permitted_tables  text        null,
    create_permission tinyint(1)  null,
    read_permission   tinyint(1)  null,
    update_permission tinyint(1)  null,
    delete_permission tinyint(1)  null,
    constraint mod_user_authorizations_ibfk_1
        foreign key (user_id) references mod_users (user_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index user_id
    on mod_user_authorizations (user_id);

create index username_2
    on mod_users (username);

create table operator_attributes
(
    operator_id          int auto_increment
        primary key,
    operator_name        varchar(255) not null,
    algorithm_realize    varchar(255) not null,
    calculate_object     text         not null,
    operator_description text         null,
    application_type     varchar(50)  null,
    material_type        varchar(50)  null,
    algorithm_type       varchar(50)  null
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index calculate_object
    on operator_attributes (calculate_object(255));

create index operator_name
    on operator_attributes (operator_name);

create table organization
(
    org_id         int auto_increment comment '组织ID'
        primary key,
    org_name       varchar(100)                       not null comment '组织名称',
    create_user_id int                                null comment '创建人ID',
    create_time    datetime default CURRENT_TIMESTAMP not null comment '创建时间',
    constraint organization_ibfk_1
        foreign key (create_user_id) references mod_users (user_id)
)
    comment '组织表' collate = utf8mb4_general_ci
                     row_format = DYNAMIC;

create table mod_projects
(
    project_id      int auto_increment
        primary key,
    project_name    varchar(255)  not null,
    creator         int           not null,
    simulation_type varchar(32)   null comment '仿真类型：结构动力学、冲击动力学、多体动力学',
    creation_time   datetime      not null,
    organization_id int           null,
    project_status  int default 0 null comment '项目状态：0-共享项目，1-私人项目',
    constraint mod_projects_ibfk_1
        foreign key (creator) references mod_users (user_id),
    constraint mod_projects_ibfk_2
        foreign key (organization_id) references organization (org_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create table file_meta
(
    id                 bigint auto_increment comment '文件唯一ID，用于API调用'
        primary key,
    file_uuid          varchar(255)                          not null comment '文件系统中的唯一标识符 (UUID)，用于防止文件名冲突',
    file_name          varchar(255)                          not null comment '用户上传时原始文件名',
    file_path          varchar(512)                          not null comment '文件在服务器上的物理存储路径',
    file_size          bigint                                null comment '文件大小 (单位: B)',
    file_type          varchar(100)                          null comment '文件的MIME类型 (例如: application/pdf)',
    description        text                                  null comment '文件描述',
    creator_id         bigint                                null comment '创建者用户ID',
    creator_name       varchar(255)                          null comment '创建者用户名 (冗余字段，方便查询)',
    storage_location   varchar(50) default 'LOCAL_DISK'      null comment '存储位置 (LOCAL_DISK, ALI_OSS等)',
    create_time        datetime    default CURRENT_TIMESTAMP null comment '创建时间',
    update_time        datetime    default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '最后更新时间',
    db_type            varchar(30)                           null comment '文件隶属于的数据库名称',
    project_id         int                                   null comment '文件所属项目ID',
    preview_image_id   varchar(64)                           null comment '预览图资源ID',
    preview_image_path varchar(512)                          null comment '预览图物理存储路径',
    preview_image_type varchar(128)                          null comment '预览图MIME类型',
    preview_image_size bigint                                null comment '预览图大小(字节)',
    constraint file_uuid
        unique (file_uuid),
    constraint fk_file_meta_project
        foreign key (project_id) references mod_projects (project_id)
)
    comment '文件元数据表' row_format = DYNAMIC;

create index idx_creator_id
    on file_meta (creator_id);

create index idx_db_type
    on file_meta (db_type);

create index idx_file_meta_project_id
    on file_meta (project_id);

create index idx_file_name
    on file_meta (file_name);

create table mod_files
(
    file_id           int auto_increment
        primary key,
    file_name         varchar(255) not null,
    file_category     varchar(50)  not null,
    stage             varchar(50)  not null,
    file_address      varchar(255) not null,
    creation_time     datetime     not null,
    modification_time datetime     null,
    project_id        int          not null,
    constraint mod_files_ibfk_1
        foreign key (project_id) references mod_projects (project_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index file_name
    on mod_files (file_name);

create index project_id
    on mod_files (project_id);

create index creator
    on mod_projects (creator);

create index organization_id
    on mod_projects (organization_id);

create index project_id
    on mod_projects (project_id);

create index project_name
    on mod_projects (project_name);

create table mod_tasks
(
    task_id          int auto_increment
        primary key,
    task_name        varchar(255)                 not null,
    creator          int                          not null,
    creation_time    datetime                     not null,
    project_id       int                          not null,
    simulation_stage varchar(50)                  null comment '仿真阶段（前处理、后处理、求解器）',
    type             varchar(50)                  null comment '任务类型（多体、结构、冲击、通用后处理）',
    status           varchar(50) default '未启动' null comment '任务状态（未启动、仿真中、暂停中）',
    compute_resource varchar(50)                  null comment '计算类型（GPU等）',
    server_id        int                          null comment '任务执行所在服务器ID',
    server_name      varchar(255)                 null comment '任务执行所在服务器名称',
    priority         int                          null comment '远程调度优先级：高=1，中=2，低=3；本地运行或未选择远程服务器时为空',
    cpu_core_need    int         default 1        not null comment 'CPU核心需求',
    memory_need      int         default 4        not null comment '内存需求(GB)',
    progress         int         default 0        not null comment '执行进度(%)',
    start_time       datetime                     null comment '任务开始时间',
    end_time         datetime                     null comment '任务结束时间',
    error_msg        varchar(512)                 null comment '失败原因',
    pid              bigint                       null comment '进程ID',
    exit_code        int                          null comment '进程退出码',
    constraint mod_tasks_ibfk_1
        foreign key (creator) references mod_users (user_id),
    constraint mod_tasks_ibfk_2
        foreign key (project_id) references mod_projects (project_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create table mod_devices
(
    device_id   int auto_increment
        primary key,
    device_type varchar(50) not null,
    base_id     int         not null,
    task_id     int         not null,
    constraint mod_devices_ibfk_1
        foreign key (base_id) references mod_base_attributes (base_id),
    constraint mod_devices_ibfk_2
        foreign key (task_id) references mod_tasks (task_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index base_id
    on mod_devices (base_id);

create index device_type
    on mod_devices (device_type);

create index task_id
    on mod_devices (task_id);

create table mod_requirements
(
    requirement_id         int auto_increment
        primary key,
    requirement_type       varchar(50) not null,
    requirement_parameters text        null,
    task_id                int         not null,
    constraint mod_requirements_ibfk_1
        foreign key (task_id) references mod_tasks (task_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index requirement_type
    on mod_requirements (requirement_type);

create index task_id
    on mod_requirements (task_id);

create index creator
    on mod_tasks (creator);

create index idx_mod_tasks_project_ctime
    on mod_tasks (project_id, creation_time);

create index idx_mod_tasks_remote_schedule
    on mod_tasks (status, server_id, priority, creation_time);

create index idx_mod_tasks_server_id
    on mod_tasks (server_id);

create index create_user_id
    on organization (create_user_id);

create table rigid_body_attributes
(
    rigid_body_attributes_id int auto_increment
        primary key,
    rigid_body_shape         int          null,
    center_of_mass           float        null,
    connection_information   varchar(255) null,
    material_attributes_id   int          not null,
    move                     varchar(255) null,
    constraint rigid_body_attributes_ibfk_1
        foreign key (material_attributes_id) references material_attributes (material_attributes_id)
)
    collate = utf8mb4_general_ci
    row_format = DYNAMIC;

create index center_of_mass
    on rigid_body_attributes (center_of_mass);

create index material_attributes_id
    on rigid_body_attributes (material_attributes_id);

create table server
(
    id            int auto_increment
        primary key,
    instance_id   varchar(255) not null,
    name          varchar(255) not null,
    ip            varchar(255) not null,
    specification varchar(255) not null,
    status        varchar(255) not null,
    cpu_cores     int          not null,
    memory        int          not null comment '(GB)',
    cpu_usage     varchar(255) not null comment '(%)',
    memory_usage  varchar(255) not null comment '(%)'
)
    collate = utf8mb4_unicode_ci;

create table simulation_data
(
    simulation_data_id int                                not null
        primary key,
    data_file_name     varchar(255)                       null,
    type               varchar(50)                        null comment '''the type of data file(e.g.stl)''',
    input_module       varchar(50)                        null comment '''the input module of data file(such as 前处理)''',
    output_module      varchar(50)                        null comment '''the output module of data file(such as 前处理)''',
    text_content       longtext                           null comment '''For text type,save this''',
    binary_content     blob                               null comment '''For binary type,save this''',
    create_time        datetime default CURRENT_TIMESTAMP null comment '''update time for the first time''',
    update_time        datetime default CURRENT_TIMESTAMP null on update CURRENT_TIMESTAMP comment '''update time after the first time''',
    description        mediumtext                         null
);

create table user_organization
(
    user_id int not null comment '用户ID',
    org_id  int not null comment '组织ID',
    primary key (user_id, org_id),
    constraint user_organization_ibfk_1
        foreign key (user_id) references mod_users (user_id),
    constraint user_organization_ibfk_2
        foreign key (org_id) references organization (org_id)
)
    comment '用户组织关联表' collate = utf8mb4_general_ci
                             row_format = DYNAMIC;

create index org_id
    on user_organization (org_id);

create definer = root@localhost view device_task_view as
select 1 AS `base_id`, 1 AS `device_name`, 1 AS `device_description`, 1 AS `task_name`;


