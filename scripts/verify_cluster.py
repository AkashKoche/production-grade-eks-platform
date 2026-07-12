#!/usr/bin/env python3

import sys
import os
from kubernetes import client, config
from kubernetes.client.rest import ApiException

def verify_eks_platform():
    print("Starting Post-Deployment EKS Cluster Validation...")

    try:
        config.load_kube_config()
    except Exception as e:
        print(f"Error loading Kubeconfig: {e}")
        return False
    v1 = client.CoreV1Api()

    #=======
    # TASK 1
    #=======

    print("\n Step 1: Checking Node Status...")
    try:
        nodes = v1.list_node(timeout_seconds=10)
        if not nodes.items:
            print("Failure: No worker nodes found registering to the cluster.")
            return False

        unready_nodes = 0
        for node in nodes.items:
            node_name = node.metadata.name

            for condition in node.status.conditions:
                if condition.type == "Ready":
                    if condition.status == "True":
                        print(f"Node [{node_name}] is healthy and Ready.")
                    else:
                        print(f"Warning: Node [{node_name}] is NOT Ready. Reason: {condition.reason}")
                        unready_nodes += 1

        if unready_nodes > 0:
            print(f"Failure: {unready_nodes} worker nodes are unhealthy.")
            return False

    except ApiException as e:
        print(f"Kubernetes API Exception while listing nodes: {e}")
        return False

    #========
    # TASK 2
    #========

    print("\n Step 2: Verifying Core System Pod Health (kube-system)...")
    try:
        pods = v1.list_namespaced_pod(namespace="kube-system", timeout_seconds=15)
        unhealthy_pods = []

        for pod in pods.items:
            pod_name = pod.metadata.name
            pod_status = pod.status.phase

            if pod_status not in ["Running", "Succeeded"]:
                unhealthy_pods.append((pod_name, pod_status))
                print(f"Unhealthy System Pod: {pod_name} Status: [{pod_status}]")
            else:
                print(f"System Pod: {pod_name} is running successfully.")

        if unhealthy_pods:
            print(f"Failure: Detected {len(unhealthy_pods)} broken system core pods.")
            return False

    except ApiException as e:
        print(f"Kubernetes API Exception while listing pods: {e}")
        return False

    print("\n All post-deployment EKS platform validations passed! Cluster is healthy.")
    return True

if __name__ == "__main__":
    success = verify_eks_platform()
    sys.exit(0 if success else 1)
