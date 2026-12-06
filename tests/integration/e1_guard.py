"""Local scope and evidence checks for the E.1 OCI lab runner."""

import configparser
import ipaddress
import json
from datetime import datetime
from pathlib import Path
import re
import sys


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read(path):
    with open(path, encoding="utf-8") as file:
        return json.load(file)


def fixture(path, profile_file, checkout, profile):
    require(not Path(path).resolve().is_relative_to(Path(checkout).resolve()),
            "keep the approved fixture outside the checkout")
    settings = read(path)
    config = configparser.ConfigParser(interpolation=None)
    config.read(profile_file)
    require(config.get(profile, "tenancy", fallback=None) == settings["tenancy_id"],
            "OCI profile tenancy differs from the fixture")
    for field in ("region", "reporting_region"):
        require(re.fullmatch(r"[a-z]{2}-[a-z]+-\d+", settings[field]), f"invalid {field}")
    for field, kind in (("tenancy_id", "tenancy"), ("parent_id", "compartment"),
                        ("compartment_id", "compartment"), ("image_id", "image")):
        require(re.fullmatch(rf"ocid1\.{kind}\.[\w.-]+", settings[field]),
                f"invalid {field}")
    require(settings["parent_id"] != settings["compartment_id"],
            "the lab must use a child compartment")
    require(settings["primary_ad"] != settings["standby_ad"], "expected distinct ADs")
    network, primary, standby, probe = [
        ipaddress.IPv4Network(settings[field]) for field in
        ("vcn_cidr", "primary_cidr", "standby_cidr", "probe_cidr")
    ]
    private_ranges = [ipaddress.IPv4Network(cidr) for cidr in
                      ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16")]
    require(any(network.subnet_of(cidr) for cidr in private_ranges), "expected a private VCN range")
    require(all(subnet.subnet_of(network) and subnet != network and subnet.prefixlen <= 29
                for subnet in (primary, standby, probe))
            and not any(first.overlaps(second) for first, second in
                        ((primary, standby), (primary, probe), (standby, probe))),
            "expected three nonoverlapping usable subnets in the VCN")
    require(settings["shape"].startswith("VM.") and ".Flex" in settings["shape"]
            and all(type(settings[field]) in (float, int) and settings[field] > 0
                    for field in ("ocpus", "memory_in_gbs")), "expected a flexible VM shape")
    require(type(settings["estimated_run_cost"]) in (float, int)
            and settings["estimated_run_cost"] > 0 and settings["cost_currency"] in ("USD", "EUR"),
            "provide the estimate per run and its currency")
    require(all(type(settings[field]) is int and 0 < settings[field] <= 14400 for field in
                ("guest_timeout",)),
            "timeouts must be positive seconds, up to 14400")
    evidence = Path(settings["evidence_directory"]).expanduser().resolve(strict=True)
    require(evidence.is_dir() and not evidence.is_relative_to(Path(checkout).resolve()),
            "keep the evidence directory outside the checkout")
    settings["evidence_directory"] = str(evidence)
    return settings


# Resource addresses are the reviewed mutation boundary. Scope inherited from
# another planned lab resource is checked against its declared reference.
WORKLOAD = {
    "oci_core_vcn.lab", "oci_core_service_gateway.lab", "oci_identity_policy.agent",
    "oci_core_route_table.private", "oci_core_security_list.agent",
    "oci_core_subnet.primary", "oci_core_subnet.standby",
    "oci_core_instance.primary",
}
CLOUD_GUARD = {"oci_cloud_guard_security_recipe.lab[0]", "oci_cloud_guard_security_zone.lab[0]"}


def check_plan(plan, expected, mode, state):
    changes = {resource["address"]: resource["change"]
               for resource in plan["resource_changes"] if resource["mode"] == "managed"}
    terraform = expected["lab"]
    addresses = WORKLOAD | CLOUD_GUARD if expected["create_security_zone"] else WORKLOAD
    require(set(changes) <= addresses, "plan contains an unreviewed resource")
    require(plan["variables"]["lab"]["value"] == terraform
            and plan["variables"]["oci_profile"]["value"] == expected["oci_profile"]
            and plan["variables"]["public_workload"]["value"] is False
            and plan["variables"]["enable_recovery"]["value"] is False
            and plan["variables"]["create_security_zone"]["value"] is expected["create_security_zone"],
            "saved plan variables differ from the approved run inputs")
    config = plan["configuration"]
    for key, region in (("oci", "region"), ("oci.cloud_guard", "reporting_region")):
        values = config["provider_config"][key]["expressions"]
        require(values["region"]["references"][0] == "var.lab." + region
                and values["auth"]["constant_value"] == "APIKey"
                and values["config_file_profile"]["references"] == ["var.oci_profile"],
                "saved plan uses an unexpected provider region or profile")
    configured = {resource["address"]: resource
                  for resource in config["root_module"]["resources"]}
    for address in changes:
        change = changes[address]
        actions = change["actions"]
        if mode == "destroy":
            require(actions in (["delete"], ["no-op"]), f"unexpected destroy action for {address}")
            if actions == ["no-op"]:
                continue
            before = change["before"]
            require(before["id"] == state.get(address), f"unverified state identity for {address}")
            require(before["freeform_tags"].get("oci-lab-e1-run") == terraform["run_id"],
                    f"missing run tag for {address}")
            require(before["compartment_id"] == terraform["compartment_id"],
                        f"wrong destroy compartment for {address}")
        else:
            require(actions == ["create"], f"unexpected setup action for {address}")
            after = change["after"]
            require(after["freeform_tags"].get("oci-lab-e1-run") == terraform["run_id"],
                    f"wrong run tag for {address}")
            require(after["compartment_id"] == terraform["compartment_id"],
                        f"wrong setup compartment for {address}")
        provider = configured[address.removesuffix("[0]")]["provider_config_key"]
        require(provider == ("oci.cloud_guard" if address in CLOUD_GUARD else "oci"),
                f"unexpected regional provider for {address}")
    if mode == "destroy":
        return
    require(set(changes) == addresses, "setup plan is missing lab resources")
    after = {address: change["after"] for address, change in changes.items()}
    vcn = after["oci_core_vcn.lab"]
    require(vcn["is_ipv6enabled"] is False and not vcn.get("ipv6cidr_blocks"),
            "expected the isolated workload VCN to use IPv4 only")
    for role in ("primary", "standby"):
        subnet = after["oci_core_subnet." + role]
        require(subnet["prohibit_public_ip_on_vnic"] is True
                and subnet["availability_domain"] == terraform[role + "_ad"]
                and subnet["cidr_block"] == terraform[role + "_cidr"],
                f"wrong privacy or placement for {role} subnet")
    primary = after["oci_core_instance.primary"]
    require(primary["create_vnic_details"][0]["assign_public_ip"] in (False, "false")
            and primary["availability_domain"] == terraform["primary_ad"],
            "wrong privacy or placement for the primary VM")
    require(configured["oci_core_instance.primary"]["expressions"]["create_vnic_details"][0]
            ["subnet_id"]["references"][0] == "oci_core_subnet.primary.id",
            "primary VM does not reference the verified private subnet")
    gateway = "oci_core_service_gateway.lab"
    require(after[gateway]["services"] == [{"service_id": terraform["service_id"]}],
            "unexpected service gateway destination")
    route = after["oci_core_route_table.private"]["route_rules"]
    route_config = configured["oci_core_route_table.private"]["expressions"]["route_rules"]
    require(len(route) == 1 and route[0]["destination"] == terraform["service_cidr"]
            and route[0]["destination_type"] == "SERVICE_CIDR_BLOCK"
            and route_config[0]["network_entity_id"]["references"][0] == gateway + ".id",
            "expected the isolated OCI service route")
    security = after["oci_core_security_list.agent"]
    egress = security["egress_security_rules"]
    require(not security.get("ingress_security_rules") and len(egress) == 1,
            "guest network must have zero ingress and one service egress rule")
    rule = egress[0]
    port = rule["tcp_options"][0]
    require(rule["destination"] == terraform["service_cidr"]
            and rule["destination_type"] == "SERVICE_CIDR_BLOCK" and rule["protocol"] == "6"
            and port["min"] == port["max"] == 443,
            "expected HTTPS egress to Oracle services")
    child = terraform["compartment_id"]
    agent_policy = (f"Allow any-user to use instance-agent-command-execution-family in compartment id {child} "
                    f"where all {{request.instance.compartment.id = '{child}', "
                    "request.instance.id = target.instance.id}")
    require(after["oci_identity_policy.agent"]["statements"] == [agent_policy],
            "unexpected agent IAM policy")
    if expected["create_security_zone"]:
        recipe = "oci_cloud_guard_security_recipe.lab"
        zone = "oci_cloud_guard_security_zone.lab"
        require(set(after[recipe + "[0]"]["security_policies"]) == set(terraform["security_policy_ids"].values())
                and configured[zone]["expressions"]["security_zone_recipe_id"]["references"][0] == recipe + "[0].id"
                and zone in configured["oci_core_vcn.lab"].get("depends_on", []),
                "expected the approved Security Zone recipe and provisioning order")


def replica_ready(replica, source_id, standby_ad, marker_time):
    return (replica["lifecycle-state"] == "AVAILABLE"
            and replica["volume-group-id"] == source_id
            and replica["availability-domain"] == standby_ad
            and bool(replica.get("time-last-synced"))
            and datetime.fromisoformat(replica["time-last-synced"].replace("Z", "+00:00")).timestamp()
            > int(marker_time))


def recovered_id(instances, group, baseline, child, standby_ad):
    members = {member["member-id"] for member in group["members"]
               if member["member-type"] == "COMPUTE_INSTANCE_MOVABLE"}
    candidates = [
        instance["id"] for instance in instances
        if instance["id"] in members and instance["id"] not in baseline
        and instance["compartment-id"] == child
        and instance["availability-domain"] == standby_ad
        and instance["lifecycle-state"] == "RUNNING"
    ]
    require(len(candidates) == 1, "standby membership and inventory did not identify one VM")
    return candidates[0]


def main(command, *args):
    if command == "fixture":
        print(json.dumps(fixture(*args)))
    elif command == "plan":
        mode, plan_path, expected_path, state_path = args
        check_plan(read(plan_path), read(expected_path), mode,
                   read(state_path) if mode == "destroy" else None)
    elif command == "replica":
        path, source, ad, timestamp = args
        return 0 if replica_ready(read(path)["data"], source, ad, timestamp) else 1
    elif command == "recovered":
        instances, group, baseline, compartment, standby_ad = args
        print(recovered_id(read(instances)["data"], read(group)["data"], set(read(baseline)),
                           compartment, standby_ad))
    else:
        raise ValueError("unknown E.1 scope check")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(*sys.argv[1:]))
    except (ValueError, KeyError, TypeError, OSError, StopIteration, IndexError,
            configparser.Error) as error:
        print(f"E.1 scope check failed: {error}", file=sys.stderr)
        sys.exit(1)
